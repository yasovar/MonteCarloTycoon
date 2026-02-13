import StoreKit

@MainActor
final class SubscriptionManager: ObservableObject {
    @Published var isPremium = false
    @Published var availableProducts: [Product] = []

    static let weeklyId = "com.montecarlotycoon.premium.weekly"
    static let monthlyId = "com.montecarlotycoon.premium.monthly"
    static let annualId = "com.montecarlotycoon.premium.annual"

    private let productIds: Set<String> = [weeklyId, monthlyId, annualId]

    func loadProducts() async {
        do {
            availableProducts = try await Product.products(for: productIds)
                .sorted { $0.price < $1.price }
        } catch {
            print("[Subscription] Failed to load products: \(error)")
        }
    }

    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                await transaction.finish()
                isPremium = true
                return true
            case .unverified:
                return false
            }
        case .pending, .userCancelled:
            return false
        @unknown default:
            return false
        }
    }

    func restorePurchases() async {
        await checkEntitlements()
    }

    func checkEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               productIds.contains(transaction.productID) {
                isPremium = true
                return
            }
        }
        isPremium = false
    }
}
