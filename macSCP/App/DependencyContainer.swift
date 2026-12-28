//
//  DependencyContainer.swift
//  macSCP
//
//  Dependency injection container for the application
//

import Foundation
import SwiftData
import Combine

@MainActor
final class DependencyContainer: ObservableObject {
    static let shared = DependencyContainer()

    // MARK: - Data Store
    lazy var dataStore: DataStore = {
        DataStore.shared
    }()

    var modelContainer: ModelContainer {
        dataStore.modelContainer
    }

    // MARK: - Keychain Service
    lazy var keychainService: KeychainServiceProtocol = {
        KeychainService.shared
    }()

    // MARK: - SSH Key Repository
    lazy var sshKeyRepository: SSHKeyRepositoryProtocol = {
        SSHKeyStorageService.shared
    }()

    // MARK: - Repositories
    lazy var connectionRepository: ConnectionRepositoryProtocol = {
        ConnectionRepository(dataStore: dataStore)
    }()

    lazy var folderRepository: FolderRepositoryProtocol = {
        FolderRepository(dataStore: dataStore)
    }()

    // MARK: - Services
    lazy var appLockManager: AppLockManager = {
        AppLockManager.shared
    }()

    lazy var biometricAuthService: BiometricAuthServiceProtocol = {
        BiometricAuthService.shared
    }()

    lazy var clipboardService: ClipboardService = {
        ClipboardService.shared
    }()

    lazy var windowManager: WindowManager = {
        WindowManager.shared
    }()

    lazy var transferSettings: TransferSettings = {
        TransferSettings.shared
    }()

    lazy var batchTransferCoordinator: BatchTransferCoordinator = {
        BatchTransferCoordinator.shared
    }()

    lazy var knownHostsManager: KnownHostsManager = {
        KnownHostsManager.shared
    }()

    // MARK: - SFTP Session Factory
    func makeSFTPSession() -> SFTPSessionProtocol {
        SFTPSession()
    }

    // MARK: - SSH Terminal Session Factory
    func makeSSHTerminalSession() -> SSHTerminalSessionProtocol {
        SSHTerminalSession()
    }

    // MARK: - S3 Session Factory
    func makeS3Session() -> S3SessionProtocol {
        S3Session()
    }


    // MARK: - File Repository Factory
    func makeFileRepository(session: SFTPSessionProtocol) -> FileRepositoryProtocol {
        FileRepository(sftpSession: session)
    }

    func makeS3FileRepository(session: S3SessionProtocol) -> FileRepositoryProtocol {
        S3FileRepository(s3Session: session)
    }

    // MARK: - ViewModel Factories

    func makeConnectionListViewModel() -> ConnectionListViewModel {
        ConnectionListViewModel(
            connectionRepository: connectionRepository,
            folderRepository: folderRepository,
            keychainService: keychainService,
            windowManager: windowManager
        )
    }

    // Each call owns a fresh transport shared only with its repository.
    func makeFileSession(for connection: Connection, password: String) -> BrowserSessionProtocol {
        switch connection.connectionType {
        case .local:
            return LocalBrowserSession(repository: makeLocalFileRepository())
        case .sftp:
            let session = makeSFTPSession()
            return SFTPBrowserSession(
                repository: makeFileRepository(session: session),
                connection: connection, password: password,
                session: session, sshKeyRepository: sshKeyRepository
            )
        case .s3:
            let session = makeS3Session()
            return S3BrowserSession(
                repository: makeS3FileRepository(session: session),
                connection: connection, secretAccessKey: password, session: session
            )
        }
    }

    func makeFileBrowserViewModel(
        connection: Connection,
        password: String,
        initialPath: String? = nil
    ) -> FileBrowserViewModel {
        FileBrowserViewModel(
            connection: connection,
            session: makeFileSession(for: connection, password: password),
            clipboardService: clipboardService,
            password: password,
            initialPath: initialPath,
            windowManager: windowManager,
            transferSettings: transferSettings,
            batchTransferCoordinator: batchTransferCoordinator
        )
    }

    func makeLocalFileRepository() -> FileRepositoryProtocol {
        LocalFileRepository()
    }

    private lazy var testLocalDirectory: URL? = {
        let process = ProcessInfo.processInfo
        guard process.environment["XCTestConfigurationFilePath"] != nil
                || process.arguments.contains("--uitesting") else {
            return nil
        }

        let fileManager = FileManager.default
        let directory = fileManager.temporaryDirectory.appendingPathComponent(
            "macSCP-LocalFixture-\(UUID())",
            isDirectory: true
        )
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: false)
            return directory
        } catch {
            preconditionFailure("Could not create the Local pane test fixture: \(error)")
        }
    }()

    func makeLocalFileBrowserViewModel(initialPath: String? = nil) -> FileBrowserViewModel {
        let connection = Connection(
            name: "Mac", host: "localhost", username: NSUserName(), connectionType: .local
        )
        return makeFileBrowserViewModel(
            connection: connection,
            password: "",
            initialPath: initialPath ?? testLocalDirectory?.path ?? LocalBookmarkService.shared.restoreAccess()?.path
        )
    }

    func makeFileInfoViewModel(file: RemoteFile, connectionName: String) -> FileInfoViewModel {
        FileInfoViewModel(file: file, connectionName: connectionName)
    }

    private init() {
        logInfo("DependencyContainer initialized", category: .app)
    }
}

// MARK: - Preview Support
extension DependencyContainer {
    static var preview: DependencyContainer {
        let container = DependencyContainer.shared
        // Configure for preview if needed
        return container
    }
}
