import Foundation

struct MenuItem: Decodable, Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let price: Int
}

struct PlacedOrder: Decodable, Equatable, Sendable {
    let id: String
    let total: Int
    let readyInMinutes: Int
}

struct ApiError: LocalizedError, Equatable {
    let message: String
    var errorDescription: String? { message }
}

/// What the screens need from the server; tests give them a fake.
protocol ShopApi: Sendable {
    func menu() async throws -> [MenuItem]
    /// `quantities` maps menu item ids to how many.
    func placeOrder(_ quantities: [String: Int]) async throws -> PlacedOrder
}

/// A GraphQL answer: the data, or the errors.
private struct GraphQLResponse<T: Decodable>: Decodable {
    struct Message: Decodable { let message: String }
    let data: T?
    let errors: [Message]?
}

/// The Mina Coffee server's GraphQL API: one POST per query, JSON in and out.
struct Api: ShopApi {
    let url: URL
    let appVersion: String
    var session: URLSession = .shared

    func menu() async throws -> [MenuItem] {
        struct Data: Decodable { let menu: [MenuItem] }
        let data: Data = try await query("{ menu { id name price } }")
        return data.menu
    }

    func placeOrder(_ quantities: [String: Int]) async throws -> PlacedOrder {
        struct Data: Decodable { let placeOrder: PlacedOrder }
        let lines = quantities.sorted { $0.key < $1.key }.map { ["itemId": $0.key, "quantity": $0.value] as [String: Any] }
        let data: Data = try await query(
            "mutation ($lines: [OrderLineInput!]!) { placeOrder(lines: $lines) { id total readyInMinutes } }",
            variables: ["lines": lines]
        )
        return data.placeOrder
    }

    private func query<T: Decodable>(_ query: String, variables: [String: Any] = [:]) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(appVersion, forHTTPHeaderField: "x-app-version") // the server logs it
        request.httpBody = try JSONSerialization.data(withJSONObject: ["query": query, "variables": variables])
        let (body, _) = try await session.data(for: request)
        let response = try JSONDecoder().decode(GraphQLResponse<T>.self, from: body)
        if let error = response.errors?.first { throw ApiError(message: error.message) }
        guard let data = response.data else { throw ApiError(message: "No data") }
        return data
    }
}
