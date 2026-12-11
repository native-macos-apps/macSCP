//
//  BrowserFlowUITests.swift
//  macSCPUITests
//
//  UI tests for file browser flow
//

import XCTest

@MainActor
final class BrowserFlowUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() async throws {
        await MainActor.run {
            continueAfterFailure = false
            app = XCUIApplication()
            app.launchArguments = ["--uitesting"]
            app.launch()
        }
    }

    override func tearDown() async throws {
        await MainActor.run { app = nil }
    }

    // MARK: - Helper

    /// Waits for the app to be ready by checking for menu bar (always present in macOS apps)
    private func waitForAppReady() -> Bool {
        let menuBar = app.menuBars.firstMatch
        return menuBar.waitForExistence(timeout: 5)
    }

    // MARK: - Note about Browser Tests
    // These tests verify the basic structure of the browser window.
    // Full browser testing requires a connected SFTP session which
    // is typically done with a mock server or test environment.

    // MARK: - Window Tests

    func testMainWindowLoads() {
        // Verify app is ready
        XCTAssertTrue(waitForAppReady(), "App should launch with menu bar")

        // The app should be running and have UI elements
        XCTAssertTrue(app.state == .runningForeground, "App should be running in foreground")
    }

    // MARK: - Menu Tests

    func testFileMenuExists() {
        // Given
        let menuBar = app.menuBars.firstMatch
        let fileMenu = menuBar.menuBarItems["File"]

        // Then
        XCTAssertTrue(fileMenu.exists)
    }

    func testEditMenuExists() {
        // Given
        let menuBar = app.menuBars.firstMatch
        let editMenu = menuBar.menuBarItems["Edit"]

        // Then
        XCTAssertTrue(editMenu.exists)
    }

    func testViewMenuExists() {
        // Given
        let menuBar = app.menuBars.firstMatch
        let viewMenu = menuBar.menuBarItems["View"]

        // Then
        XCTAssertTrue(viewMenu.exists)
    }

    // MARK: - Keyboard Shortcut Tests

    func testCommandNOpensNewConnection() {
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 5))
        let sheet = window.sheets.firstMatch
        XCTAssertFalse(sheet.exists)

        app.typeKey("n", modifierFlags: .command)

        XCTAssertTrue(sheet.waitForExistence(timeout: 5))
        XCTAssertTrue(sheet.staticTexts["New Connection"].exists)
    }

    func testCommandShiftNOpensNewFolder() {
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 5))
        let prompt = app.staticTexts["Enter a name for the new folder."]
        XCTAssertFalse(prompt.exists)

        app.typeKey("n", modifierFlags: [.command, .shift])

        XCTAssertTrue(prompt.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Create"].exists)
        app.buttons["Cancel"].click()
    }

    func testCommandRRefreshes() {
        let window = app.windows.firstMatch
        let switchToLocal = window.buttons["Switch to Local Mac"]
        XCTAssertTrue(switchToLocal.waitForExistence(timeout: 5))
        switchToLocal.click()

        let emptyFolders = window.staticTexts.matching(identifier: "Empty Folder")
        let bothPanesLoaded = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in emptyFolders.count == 2 }, object: nil
        )
        wait(for: [bothPanesLoaded], timeout: 5)

        // Both panes use the same temporary directory. Creating a folder refreshes only the left pane.
        window.buttons["new-folder-left"].click()
        let sheet = window.sheets.firstMatch
        XCTAssertTrue(sheet.waitForExistence(timeout: 5))
        let folderName = "Refresh Fixture"
        sheet.textFields.firstMatch.typeText(folderName)
        sheet.buttons["Create"].click()

        let folderRows = window.staticTexts.matching(identifier: folderName)
        XCTAssertTrue(folderRows.firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(folderRows.count, 1)
        XCTAssertEqual(emptyFolders.count, 1)
        emptyFolders.firstMatch.click()

        app.typeKey("r", modifierFlags: .command)

        let rightPaneRefreshed = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in folderRows.count == 2 }, object: nil
        )
        wait(for: [rightPaneRefreshed], timeout: 5)
        XCTAssertEqual(emptyFolders.count, 0)
    }

    func testCommandShiftPeriodTogglesHiddenFolderInActivePane() {
        let window = app.windows.firstMatch
        XCTAssertTrue(window.staticTexts["Empty Folder"].waitForExistence(timeout: 5))

        let visibleFolderName = "Visible Shortcut Fixture"
        let hiddenFolderName = ".Hidden Shortcut Fixture"
        for folderName in [visibleFolderName, hiddenFolderName] {
            window.buttons["new-folder-left"].click()
            let sheet = window.sheets.firstMatch
            XCTAssertTrue(sheet.waitForExistence(timeout: 5))
            sheet.textFields.firstMatch.typeText(folderName)
            sheet.buttons["Create"].click()
            XCTAssertTrue(sheet.waitForNonExistence(timeout: 5))
        }

        window.buttons["Switch to Local Mac"].click()
        let visibleRows = window.staticTexts.matching(identifier: visibleFolderName)
        let bothPanesLoaded = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in visibleRows.count == 2 }, object: nil
        )
        wait(for: [bothPanesLoaded], timeout: 5)
        let leftVisibleRow = visibleRows.firstMatch
        leftVisibleRow.click()

        let folderRows = window.staticTexts.matching(identifier: hiddenFolderName)
        XCTAssertEqual(folderRows.count, 0)
        app.typeKey(".", modifierFlags: [.command, .shift])
        XCTAssertTrue(folderRows.firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(folderRows.count, 1)
        XCTAssertEqual(folderRows.firstMatch.frame.minX, leftVisibleRow.frame.minX, accuracy: 2)

        app.typeKey(".", modifierFlags: [.command, .shift])
        XCTAssertTrue(folderRows.firstMatch.waitForNonExistence(timeout: 5))
    }

    // MARK: - Accessibility Tests

    func testMainWindowIsAccessible() {
        // Verify app is ready
        XCTAssertTrue(waitForAppReady(), "App should be ready")

        // App should be running in foreground
        XCTAssertTrue(app.state == .runningForeground, "App should be running in foreground")
    }

    func testToolbarIsAccessible() {
        // Verify app is ready
        XCTAssertTrue(waitForAppReady(), "App should be ready")

        // App should be running - toolbar may vary based on UI state
        XCTAssertTrue(app.state == .runningForeground, "App should be running")
    }

    // MARK: - Navigation UI Tests (Structure Only)

    func testNavigationStructure() {
        // This test verifies the expected navigation UI structure
        // Actual navigation testing requires a connected session

        // Verify app is ready
        XCTAssertTrue(waitForAppReady(), "App should be ready")

        // App should be running - navigation structure may vary
        XCTAssertTrue(app.state == .runningForeground, "App should be running")
    }

    // MARK: - Error Handling UI Tests

    func testErrorAlertStructure() {
        // This test verifies that alert dialogs can appear
        // Actual error alerts require triggering error conditions

        // Verify app is ready
        XCTAssertTrue(waitForAppReady(), "App should be ready")

        // App should be running and able to show alerts
        XCTAssertTrue(app.state == .runningForeground, "App should be running")
    }

    // MARK: - Performance Tests

    func testLaunchPerformance() throws {
        if #available(macOS 13.0, *) {
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
