import CryptoKit
import XCTest
@testable import macSCP

@MainActor
final class SSHKeychainIntegrationTests: XCTestCase {
    func testSaveReadDeleteUsingSystemKeychain() throws {
        guard ProcessInfo.processInfo.environment["MACSCP_RUN_KEYCHAIN_TESTS"] == "1" else {
            throw XCTSkip("Set MACSCP_RUN_KEYCHAIN_TESTS=1 to test the macOS Keychain.")
        }

        let namespace = "macSCP.integration.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: namespace))
        defer { defaults.removePersistentDomain(forName: namespace) }
        let sut = SSHKeyStorageService(service: namespace, metadataKey: namespace, userDefaults: defaults)
        let key = Curve25519.Signing.PrivateKey().rawRepresentation.base64EncodedString()
        let item = try sut.saveKey(name: "Integration test", privateKeyContent: key)
        defer {
            if sut.getKey(by: item.id) != nil {
                XCTAssertNoThrow(try sut.deleteKey(id: item.id))
            }
        }

        let reopened = SSHKeyStorageService(service: namespace, metadataKey: namespace, userDefaults: defaults)
        XCTAssertNotNil(reopened.getKey(by: item.id))
        XCTAssertTrue(try reopened.getPrivateKeyContent(for: item.id) == key)
        try reopened.deleteKey(id: item.id)
        XCTAssertNil(reopened.getKey(by: item.id))
        XCTAssertNil(try reopened.getPrivateKeyContent(for: item.id))
    }
}
