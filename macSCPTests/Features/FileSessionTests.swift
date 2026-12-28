import XCTest
@testable import macSCP

@MainActor
final class FileSessionTests: XCTestCase {
    private let container = DependencyContainer.shared

    private func editorData(_ type: ConnectionType) -> FileEditorWindowData {
        FileEditorWindowData(
            filePath: "/test.txt", fileName: "test.txt", content: "original",
            connection: Connection(
                name: "Test", host: "example.com", username: "user", connectionType: type,
                s3Bucket: type == .s3 ? "test-bucket" : nil
            ),
            password: "test"
        )
    }

    func testFactoryCreatesIndependentTransports() throws {
        let connection = editorData(.sftp).connection
        let browser = try XCTUnwrap(container.makeFileSession(for: connection, password: "test") as? SFTPBrowserSession)
        let editor = try XCTUnwrap(container.makeFileSession(for: connection, password: "test") as? SFTPBrowserSession)
        XCTAssertFalse(browser.session as AnyObject === editor.session as AnyObject)
        XCTAssertTrue(editor.repository is FileRepository)

        let s3 = editorData(.s3).connection
        let first = try XCTUnwrap(container.makeFileSession(for: s3, password: "test") as? S3BrowserSession)
        let second = try XCTUnwrap(container.makeFileSession(for: s3, password: "test") as? S3BrowserSession)
        XCTAssertFalse(first.session as AnyObject === second.session as AnyObject)
        XCTAssertTrue(second.repository is S3FileRepository)
    }

    func testSFTPEditorSavesAfterBrowserDisconnects() async throws {
        let data = editorData(.sftp)
        let browserTransport = MockSFTPSession()
        let editorTransport = MockSFTPSession()
        func session(_ transport: MockSFTPSession) -> SFTPBrowserSession {
            SFTPBrowserSession(
                repository: container.makeFileRepository(session: transport),
                connection: data.connection, password: data.password, session: transport,
                sshKeyRepository: container.sshKeyRepository
            )
        }
        let browser = session(browserTransport)
        try await browser.connect()
        let editor = try await FileEditorWindow.makeViewModel(for: data, session: session(editorTransport))
        await browser.disconnect()
        let connected = await editorTransport.isConnected
        XCTAssertTrue(connected)
        editor.content = "edited"
        let saved = await editor.save()
        let wrote = await editorTransport.writeFileContentCalled
        XCTAssertTrue(saved && wrote)
        await editor.cleanup()
        let disconnected = await editorTransport.disconnectCalled
        XCTAssertTrue(disconnected)
    }

    func testS3EditorReloadsAndDisconnects() async throws {
        let data = editorData(.s3)
        let transport = MockS3Session()
        let session = S3BrowserSession(
            repository: container.makeS3FileRepository(session: transport),
            connection: data.connection, secretAccessKey: data.password, session: transport
        )
        let editor = try await FileEditorWindow.makeViewModel(for: data, session: session)
        let connected = await transport.isConnected
        XCTAssertTrue(connected)
        await editor.reload()
        let read = await transport.readFileContentCalled
        XCTAssertTrue(read)
        await editor.cleanup()
        let disconnected = await transport.disconnectCalled
        XCTAssertTrue(disconnected)
    }

    func testFailedConnectionReleasesEditorSession() async {
        let data = editorData(.sftp)
        let transport = MockSFTPSession(error: AppError.authenticationFailed)
        let session = SFTPBrowserSession(
            repository: container.makeFileRepository(session: transport),
            connection: data.connection, password: data.password, session: transport,
            sshKeyRepository: container.sshKeyRepository
        )
        do {
            _ = try await FileEditorWindow.makeViewModel(for: data, session: session)
            XCTFail("Expected authentication to fail")
        } catch AppError.authenticationFailed {
            let disconnected = await transport.disconnectCalled
            XCTAssertTrue(disconnected)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
