//
//  SSHKeyStorageServiceTests.swift
//  macSCPTests
//
//  Tests for In-App SSH Key Storage, SSHKeyParser, and SFTPChannelHandler subsystem synchronization
//

import XCTest
import os
import CryptoKit
import NIOCore
import NIOEmbedded
import NIOSSH
@testable import macSCP

private final class InMemoryKeychain: KeychainStoreProtocol {
    private let items = OSAllocatedUnfairLock(initialState: [String: [String: Data]]())
    let failure: AppError?

    init(failure: AppError? = nil) {
        self.failure = failure
    }

    func save(_ data: Data, service: String, account: String) throws {
        if failure == .keychainSaveFailed { throw AppError.keychainSaveFailed }
        items.withLock { $0[service, default: [:]][account] = data }
    }

    func readIfPresent(service: String, account: String) throws -> Data? {
        if failure == .keychainReadFailed { throw AppError.keychainReadFailed }
        return items.withLock { $0[service]?[account] }
    }

    func delete(service: String, account: String) throws {
        if failure == .keychainDeleteFailed { throw AppError.keychainDeleteFailed }
        items.withLock { $0[service]?[account] = nil }
    }
}

@MainActor
final class SSHKeyStorageServiceTests: XCTestCase {
    private let testKeyName = "Test-Ed25519-Key"
    private let namespace = "macSCP.unit.\(UUID().uuidString)"

    private func storage(_ store: KeychainStoreProtocol) throws -> SSHKeyStorageService {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: namespace))
        addTeardownBlock { [namespace] in
            UserDefaults(suiteName: namespace)?.removePersistentDomain(forName: namespace)
        }
        return SSHKeyStorageService(store: store, service: namespace, metadataKey: namespace, userDefaults: defaults)
    }

    func testSSHKeyParser_InspectEd25519Key() throws {
        // Raw 32-byte Ed25519 seed encoded in Base64
        let rawSeed = Curve25519.Signing.PrivateKey().rawRepresentation
        let base64Seed = rawSeed.base64EncodedString()

        let metadata = try SSHKeyParser.inspectKey(from: base64Seed)
        XCTAssertEqual(metadata.keyType, "Ed25519")
        XCTAssertTrue(metadata.fingerprint.hasPrefix("SHA256:"))
        XCTAssertNotNil(metadata.publicKeyString)
        XCTAssertTrue(metadata.publicKeyString!.hasPrefix("ssh-ed25519"))
    }

    func testSSHKeyStorageService_SaveRetrieveDelete() throws {
        let sut = try storage(InMemoryKeychain())
        let rawSeed = Curve25519.Signing.PrivateKey().rawRepresentation
        let base64Seed = rawSeed.base64EncodedString()

        // 1. Save
        let item = try sut.saveKey(name: testKeyName, privateKeyContent: base64Seed)

        XCTAssertEqual(item.name, testKeyName)
        XCTAssertEqual(item.keyType, "Ed25519")
        XCTAssertTrue(item.fingerprint.hasPrefix("SHA256:"))

        // 2. Retrieve metadata
        let retrieved = sut.getKey(by: item.id)
        XCTAssertNotNil(retrieved)
        XCTAssertEqual(retrieved?.id, item.id)
        XCTAssertEqual(retrieved?.name, testKeyName)

        // 3. Retrieve private key from Keychain
        let retrievedContent = try sut.getPrivateKeyContent(for: item.id)
        XCTAssertTrue(retrievedContent == base64Seed)

        // 4. Delete
        try sut.deleteKey(id: item.id)

        XCTAssertNil(sut.getKey(by: item.id))
        XCTAssertNil(try sut.getPrivateKeyContent(for: item.id))
    }

    func testMissingKeyReturnsNil() throws {
        let sut = try storage(InMemoryKeychain())
        XCTAssertNil(try sut.getPrivateKeyContent(for: UUID()))
    }

    func testUnreadableKeyThrowsInsteadOfReportingMissing() throws {
        let sut = try storage(InMemoryKeychain(failure: .keychainReadFailed))
        XCTAssertThrowsError(try sut.getPrivateKeyContent(for: UUID())) {
            XCTAssertEqual($0 as? AppError, .keychainReadFailed)
        }
    }

    func testInvalidKeyDataThrowsReadError() throws {
        let store = InMemoryKeychain()
        let sut = try storage(store)
        let id = UUID()
        for data in [Data([0xff]), Data(), Data("  ".utf8)] {
            try store.save(data, service: namespace, account: id.uuidString)
            XCTAssertThrowsError(try sut.getPrivateKeyContent(for: id)) {
                XCTAssertEqual($0 as? AppError, .keychainReadFailed)
            }
        }
    }

    func testFailedSaveDoesNotCreateMetadata() throws {
        let sut = try storage(InMemoryKeychain(failure: .keychainSaveFailed))
        let key = Curve25519.Signing.PrivateKey().rawRepresentation.base64EncodedString()
        XCTAssertThrowsError(try sut.saveKey(name: testKeyName, privateKeyContent: key)) {
            XCTAssertEqual($0 as? AppError, .keychainSaveFailed)
        }
        XCTAssertTrue(sut.getAllKeys().isEmpty)
    }

    func testFailedDeletePreservesKeyAndMetadata() throws {
        let sut = try storage(InMemoryKeychain(failure: .keychainDeleteFailed))
        let key = Curve25519.Signing.PrivateKey().rawRepresentation.base64EncodedString()
        let item = try sut.saveKey(name: testKeyName, privateKeyContent: key)
        XCTAssertThrowsError(try sut.deleteKey(id: item.id)) {
            XCTAssertEqual($0 as? AppError, .keychainDeleteFailed)
        }
        XCTAssertNotNil(sut.getKey(by: item.id))
        XCTAssertTrue(try sut.getPrivateKeyContent(for: item.id) == key)
    }

    func testKeychainFailureStopsSFTPAndTerminalBeforeAuthentication() async throws {
        let sut = try storage(InMemoryKeychain(failure: .keychainReadFailed))
        let keyID = UUID()
        let connection = Connection(
            name: "Test", host: "example.com", username: "user", authMethod: .privateKey, sshKeyId: keyID
        )
        let transport = MockSFTPSession()
        let session = SFTPBrowserSession(
            repository: MockFileRepository(), connection: connection, password: "",
            session: transport, sshKeyRepository: sut
        )
        do {
            try await session.connect()
            XCTFail("Expected Keychain read failure")
        } catch {
            XCTAssertEqual(error as? AppError, .keychainReadFailed)
        }
        let sftpCalled = await transport.connectKeyCalled
        XCTAssertFalse(sftpCalled)

        let terminal = MockSSHTerminalSession()
        let vm = TerminalViewModel(
            data: TerminalWindowData(
                connectionId: connection.id, connectionName: connection.name, host: connection.host,
                port: connection.port, username: connection.username, password: "",
                authMethod: .privateKey, sshKeyId: keyID
            ),
            sessionFactory: { terminal },
            keyContentProvider: { try sut.getPrivateKeyContent(for: $0) }
        )
        await vm.connect()
        XCTAssertEqual(vm.connectionState, .failed(.keychainReadFailed))
        let terminalCalled = await terminal.connectPrivateKeyCalled
        XCTAssertFalse(terminalCalled)
    }

    func testSFTPChannelHandler_SubsystemSuccess() async throws {
        let handler = SFTPChannelHandler()
        let channel = EmbeddedChannel(handler: handler)
        defer { _ = try? channel.finish() }
        let promise = channel.eventLoop.makePromise(of: Void.self)
        handler.setSubsystemPromise(promise)

        // Simulate ChannelSuccessEvent
        channel.pipeline.fireUserInboundEventTriggered(ChannelSuccessEvent())

        // The promise should succeed
        try await promise.futureResult.get()
    }

    func testSFTPChannelHandler_SubsystemFailure() async throws {
        let handler = SFTPChannelHandler()
        let channel = EmbeddedChannel(handler: handler)
        defer { _ = try? channel.finish() }
        let promise = channel.eventLoop.makePromise(of: Void.self)
        handler.setSubsystemPromise(promise)

        // Simulate ChannelFailureEvent
        channel.pipeline.fireUserInboundEventTriggered(ChannelFailureEvent())

        // The promise should fail
        do {
            try await promise.futureResult.get()
            XCTFail("Promise should have failed on ChannelFailureEvent")
        } catch {
            // Expected
            XCTAssertTrue(error.localizedDescription.contains("SFTP subsystem was rejected"))
        }
    }
}
