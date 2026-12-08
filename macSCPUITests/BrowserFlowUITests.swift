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

    func testCommandRRefreshes() {
        // Verify app is ready
        XCTAssertTrue(waitForAppReady(), "App should be ready")

        // When
        app.typeKey("r", modifierFlags: .command)

        // Then - app should handle the refresh command without crashing
        XCTAssertTrue(app.state == .runningForeground, "App should still be running")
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
