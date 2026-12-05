import Shared
import SwiftUI

/// The menu, a basket, and an Order button: the same guest order as in the other apps.
struct MenuView: View {
    let api: any ShopApi
    @State private var menu: [MenuItem] = []
    @State private var basket: [String: Int] = [:]
    @State private var status: String?

    private var count: Int { basket.values.reduce(0, +) }

    /// The shared Kotlin rule (android/shared/), the same as the Android app's; the server's total
    /// is what the customer pays. Kotlin's Int is Int32 in Swift.
    private var estimate: Int {
        let lines = menu.compactMap { item in
            basket[item.id].map { BasketLine(price: Int32(item.price), quantity: Int32($0)) }
        }
        return Int(Prices.shared.estimatedTotal(lines: lines, member: false))
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Mina Coffee").font(.largeTitle)
            List(menu) { item in
                HStack {
                    VStack(alignment: .leading) {
                        Text(item.name).font(.headline)
                        Text("\(item.price) riel")
                    }
                    Spacer()
                    Text("\(basket[item.id, default: 0])")
                    Button("+") { basket[item.id, default: 0] += 1 }
                        .accessibilityLabel("Add \(item.name)")
                }
            }
            .listStyle(.plain)
            if count > 0 {
                Text("About \(estimate) riel with tax")
            }
            if let status { Text(status) }
            Button("Order \(count)") {
                Task { await order() }
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .disabled(count == 0)
        }
        .padding()
        .task {
            do {
                menu = try await api.menu()
            } catch {
                status = String(localized: "Could not load the menu: \(error.localizedDescription)")
            }
        }
    }

    private func order() async {
        do {
            let order = try await api.placeOrder(basket)
            basket = [:]
            status = String(localized: "Order \(order.id): \(order.total) riel, ready in \(order.readyInMinutes) minutes")
        } catch {
            status = String(localized: "Could not order: \(error.localizedDescription)")
        }
    }
}
