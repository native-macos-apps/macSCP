import XCTest
@testable import macSCP

final class S3LocalConnectionTests: XCTestCase {
    func testListBucketsOverLocalHTTP() async throws {
        let environment = ProcessInfo.processInfo.environment
        guard let key = environment["MACSCP_LOCAL_S3_KEY_ID"],
              let secret = environment["MACSCP_LOCAL_S3_SECRET"] else {
            throw XCTSkip("Set local S3 test credentials to run against 127.0.0.1:9000.")
        }
        let endpoint = try XCTUnwrap(S3PathResolver.endpoint("127.0.0.1:9000", useHTTPS: false))
        XCTAssertEqual(endpoint, "http://127.0.0.1:9000")
        let session = S3Session()
        try await session.connect(accessKeyId: key, secretAccessKey: secret,
                                  region: "us-east-1", bucket: "", endpoint: endpoint)
        let connected = await session.isConnected
        await session.disconnect()
        XCTAssertTrue(connected)
    }
}
