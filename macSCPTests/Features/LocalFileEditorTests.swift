import XCTest
@testable import macSCP

@MainActor
final class LocalFileEditorTests: XCTestCase {
    func testLocalEditorOpensBrowserContentAndSavesAndReloadsOnDisk() async throws {
        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".txt")
        defer { try? FileManager.default.removeItem(at: file) }
        try "On disk".write(to: file, atomically: true, encoding: .utf8)

        let container = DependencyContainer.shared
        let browser = container.makeLocalFileBrowserViewModel(initialPath: file.deletingLastPathComponent().path)
        let info = try await browser.fileRepository.getFileInfo(at: file.path)
        browser.openEditor(for: info, content: "Browser snapshot")
        let id = try XCTUnwrap(browser.pendingEditorWindowId)
        defer { container.windowManager.removeFileEditorData(for: id) }
        let data = try XCTUnwrap(container.windowManager.getFileEditorData(for: id))
        let session = container.makeFileSession(for: data.connection, password: data.password)
        XCTAssertTrue(session.isLocal)
        let editor = try await FileEditorWindow.makeViewModel(for: data, session: session)
        await browser.disconnect()
        XCTAssertEqual(editor.content, "Browser snapshot")
        XCTAssertFalse(editor.hasChanges)

        editor.content = "Đã sửa"
        let saved = await editor.save()
        XCTAssertTrue(saved)
        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), "Đã sửa")

        try "Updated externally".write(to: file, atomically: true, encoding: .utf8)
        await editor.reload()
        XCTAssertEqual(editor.content, "Updated externally")
        XCTAssertFalse(editor.hasChanges)
        await editor.cleanup()
    }
}
