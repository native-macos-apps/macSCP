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

    func makeFileBrowserViewModel(
        connection: Connection,
        sftpSession: SFTPSessionProtocol,
        password: String
    ) -> FileBrowserViewModel {
        let fileRepository = makeFileRepository(session: sftpSession)
        return FileBrowserViewModel(
            connection: connection,
            sftpSession: sftpSession,
            fileRepository: fileRepository,
            clipboardService: clipboardService,
            password: password,
            sshKeyRepository: sshKeyRepository,
            windowManager: windowManager,
            transferSettings: transferSettings,
            batchTransferCoordinator: batchTransferCoordinator
        )
    }

    func makeS3FileBrowserViewModel(
        connection: Connection,
        s3Session: S3SessionProtocol,
        secretAccessKey: String
    ) -> FileBrowserViewModel {
        let fileRepository = makeS3FileRepository(session: s3Session)
        return FileBrowserViewModel(
            connection: connection,
            s3Session: s3Session,
            fileRepository: fileRepository,
            clipboardService: clipboardService,
            secretAccessKey: secretAccessKey,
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
        let localRepo = makeLocalFileRepository()
        return FileBrowserViewModel(
            localRepository: localRepo,
            clipboardService: clipboardService,
            initialPath: initialPath ?? testLocalDirectory?.path ?? LocalBookmarkService.shared.restoreAccess()?.path,
            windowManager: windowManager,
            transferSettings: transferSettings,
            batchTransferCoordinator: batchTransferCoordinator
        )
    }

    func makeFileEditorViewModel(
        filePath: String,
        fileName: String,
        content: String,
        sftpSession: SFTPSessionProtocol
    ) -> FileEditorViewModel {
        let fileRepository = makeFileRepository(session: sftpSession)
        return FileEditorViewModel(
            filePath: filePath,
            fileName: fileName,
            initialContent: content,
            fileRepository: fileRepository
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
