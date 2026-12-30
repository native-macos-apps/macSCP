import Smithy
import SmithyHTTPAPI
import XCTest
@testable import macSCP

private actor MockS3HTTPClient: HTTPClient {
    private var responses: [HTTPResponse]
    private(set) var requests: [HTTPRequest] = []

    init(_ responses: [HTTPResponse]) {
        self.responses = responses
    }

    func send(request: HTTPRequest) async throws -> HTTPResponse {
        requests.append(request)
        guard !responses.isEmpty else {
            XCTFail("Unexpected S3 request")
            throw URLError(.badServerResponse)
        }
        return responses.removeFirst()
    }
}

@MainActor
final class S3SDKTests: XCTestCase {
    private func connect(_ session: S3Session, bucket: String) async throws {
        try await session.connect(accessKeyId: "test", secretAccessKey: "test",
                                  region: "us-east-1", bucket: bucket,
                                  endpoint: "http://storage.invalid:9000")
    }

    func testAccountConnectionListsBuckets() async throws {
        let client = MockS3HTTPClient([.init(statusCode: .ok, body: .data(Data(
            "<ListAllMyBucketsResult><Buckets/></ListAllMyBucketsResult>".utf8
        )))])
        let session = S3Session(httpClientEngine: client)
        try await connect(session, bucket: " ")
        let requests = await client.requests
        XCTAssertEqual(requests.map(\.method), [.get])
        XCTAssertEqual(requests.first?.path, "/")
        let connected = await session.isConnected
        XCTAssertTrue(connected)
    }

    func testBucketConnectionAndPaginatedListing() async throws {
        let first = """
        <ListBucketResult><IsTruncated>true</IsTruncated><NextContinuationToken>next</NextContinuationToken>
        <Contents><Key>docs/a.txt</Key><Size>12</Size></Contents></ListBucketResult>
        """
        let last = """
        <ListBucketResult><IsTruncated>false</IsTruncated>
        <Contents><Key>docs/b.txt</Key><Size>34</Size></Contents></ListBucketResult>
        """
        let client = MockS3HTTPClient([
            .init(statusCode: .ok),
            .init(statusCode: .ok, body: .data(Data(first.utf8))),
            .init(statusCode: .ok, body: .data(Data(last.utf8)))
        ])
        let session = S3Session(httpClientEngine: client)
        try await connect(session, bucket: " photos ")
        let files = try await session.listFiles(at: "/docs")
        XCTAssertEqual(files.map(\.name), ["a.txt", "b.txt"])
        XCTAssertEqual(files.map(\.size), [12, 34])

        let requests = await client.requests
        XCTAssertEqual(requests.map(\.method), [.head, .get, .get])
        let head = try XCTUnwrap(requests.first)
        XCTAssertEqual(head.host, "storage.invalid")
        XCTAssertEqual(head.destination.port, 9000)
        XCTAssertEqual(head.destination.scheme, .http)
        XCTAssertEqual(head.path, "/photos")
        let pages = requests.dropFirst()
        for page in pages {
            XCTAssertEqual(page.queryItems?.first { $0.name == "prefix" }?.value, "docs%2F")
        }
        let tokens = pages.map { page in
            page.queryItems?.first { $0.name == "continuation-token" }?.value
        }
        XCTAssertEqual(tokens, [nil, "next"])
    }

    func testMissingBucketLeavesSessionDisconnected() async throws {
        let client = MockS3HTTPClient([.init(statusCode: .notFound)])
        let session = S3Session(httpClientEngine: client)
        do {
            try await connect(session, bucket: "missing")
            XCTFail("Expected HeadBucket to fail")
        } catch AppError.s3BucketNotFound {}
        let connected = await session.isConnected
        XCTAssertFalse(connected)
        do {
            _ = try await session.listFiles(at: "/")
            XCTFail("Expected the failed client to be discarded")
        } catch AppError.notConnected {}
        let requests = await client.requests
        XCTAssertEqual(requests.map(\.method), [.head])
    }
}
