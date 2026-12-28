import XCTest
@testable import macSCP

final class S3EndpointTests: XCTestCase {
    func testSwitchTransportPreservesEndpointAndObjectPath() throws {
        let address = "127.0.0.1:9000/storage"
        XCTAssertEqual(S3PathResolver.normalizeEndpointURL(address)?.scheme, "https")
        let saved = try XCTUnwrap(S3PathResolver.endpoint(address, useHTTPS: false))
        XCTAssertEqual(saved, "http://" + address)
        let endpoint = try XCTUnwrap(S3PathResolver.normalizeEndpointURL(saved))
        let resolver = S3PathResolver(endpointURL: endpoint, usesPathStyleURLs: true)
        XCTAssertEqual(resolver.buildObjectURL(bucket: "files", forKey: "a b")?.absoluteString,
                       saved + "/files/a%20b")
        XCTAssertEqual(S3PathResolver.endpoint(saved, useHTTPS: true), "https://" + address)
        XCTAssertEqual(S3PathResolver.endpoint("https://" + address, useHTTPS: false), saved)
    }

    func testDefaultAWSHasNoHTTPOverride() {
        XCTAssertNil(S3PathResolver.endpoint("  ", useHTTPS: false))
    }
}
