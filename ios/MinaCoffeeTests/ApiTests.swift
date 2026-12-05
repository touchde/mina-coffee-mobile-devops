import Foundation
import Testing
@testable import MinaCoffee

/// Answers every request with a fixed body, and keeps the last request.
final class StubProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var body = Data()
    nonisolated(unsafe) static var lastRequest: URLRequest?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        StubProtocol.lastRequest = request
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: StubProtocol.body)
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

// The API client against a stubbed network: what it sends, and how it reads the answers.
@Suite(.serialized)
struct ApiTests {
    let api: Api = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubProtocol.self]
        return Api(url: URL(string: "http://test/graphql")!, appVersion: "0.1.0 (7)", session: URLSession(configuration: configuration))
    }()

    @Test func readsTheMenu() async throws {
        StubProtocol.body = Data(#"{"data":{"menu":[{"id":"latte","name":"Latte","price":6000}]}}"#.utf8)

        #expect(try await api.menu() == [MenuItem(id: "latte", name: "Latte", price: 6000)])
        #expect(StubProtocol.lastRequest?.value(forHTTPHeaderField: "x-app-version") == "0.1.0 (7)")
    }

    @Test func readsThePlacedOrder() async throws {
        StubProtocol.body = Data(#"{"data":{"placeOrder":{"id":"ORD-1001","total":13200,"readyInMinutes":5}}}"#.utf8)

        #expect(try await api.placeOrder(["latte": 2]) == PlacedOrder(id: "ORD-1001", total: 13200, readyInMinutes: 5))
    }

    @Test func throwsTheServersError() async {
        StubProtocol.body = Data(#"{"errors":[{"message":"No menu item \"tea\""}],"data":null}"#.utf8)

        await #expect(throws: ApiError(message: #"No menu item "tea""#)) { try await api.menu() }
    }
}
