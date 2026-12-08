//
//  AnalyticsServiceTests.swift
//  macSCPTests
//
//  Tests for AnalyticsService verifying thread-safe atomic counter updates and batch tracking.
//

import XCTest
@testable import macSCP

final class AnalyticsServiceTests: XCTestCase {

    func testLegacyStatisticsRoundTripThroughConsolidatedRecord() throws {
        let suiteName = "AnalyticsServiceTests.\(UUID())"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let firstLaunch = Date(timeIntervalSince1970: 1_700_000_000)
        defaults.set(firstLaunch, forKey: "com.macSCP.firstLaunchDate")
        defaults.set(12, forKey: "com.macSCP.sessionCount")
        defaults.set(3, forKey: "com.macSCP.totalConnectionsCreated")
        defaults.set(27, forKey: "com.macSCP.totalFilesTransferred")

        var stats = AnalyticsService.Statistics(defaults: defaults)
        XCTAssertEqual(stats.firstLaunchDate, firstLaunch)
        XCTAssertEqual(stats.sessionCount, 12)
        XCTAssertEqual(stats.totalConnectionsCreated, 3)
        XCTAssertEqual(stats.totalFilesTransferred, 27)

        stats.totalFilesTransferred += 4
        stats.save(to: defaults)

        XCTAssertEqual(AnalyticsService.Statistics(defaults: defaults), stats)
    }

    func testConcurrentAnalyticsTracking_ThreadSafeNoRace() async {
        let initialCount = AnalyticsService.totalFilesTransferred
        let taskCount = 50
        let incrementsPerTask = 10

        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<taskCount {
                group.addTask {
                    for _ in 0..<incrementsPerTask {
                        _ = AnalyticsService.incrementFilesTransferred(by: 1)
                    }
                }
            }
        }

        let expectedCount = initialCount + (taskCount * incrementsPerTask)
        XCTAssertEqual(
            AnalyticsService.totalFilesTransferred,
            expectedCount,
            "Concurrent increments to totalFilesTransferred must be atomic with zero lost updates"
        )
    }

    func testBatchTransferredTracking() {
        let initialCount = AnalyticsService.totalFilesTransferred
        AnalyticsService.trackBatchTransferred(
            protocol: .sftp,
            fileCount: 42,
            totalBytes: 1024 * 1024,
            isUpload: true
        )
        XCTAssertEqual(AnalyticsService.totalFilesTransferred, initialCount + 42)
    }
}
