import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var subscriptionManager: SubscriptionManager
    @State private var selectedIndex = 1  // default to annual (recommended)
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @Environment(\.dismiss) private var dismiss

    // Fallback tiers when products haven't loaded
    private let fallbackTiers: [(name: String, price: String, period: String, badge: String?)] = [
        ("Weekly", "$4.99", "/week", nil),
        ("Annual", "$29.99", "/year", "BEST VALUE"),
        ("Monthly", "$9.99", "/month", nil)
    ]

    // Sort loaded products: weekly, annual, monthly
    private var sortedProducts: [Product] {
        let products = subscriptionManager.availableProducts
        let order = [SubscriptionManager.weeklyId, SubscriptionManager.annualId, SubscriptionManager.monthlyId]
        return products.sorted { a, b in
            let ai = order.firstIndex(of: a.id) ?? 99
            let bi = order.firstIndex(of: b.id) ?? 99
            return ai < bi
        }
    }

    private var hasProducts: Bool { !sortedProducts.isEmpty }

    private func badgeFor(_ product: Product) -> String? {
        product.id == SubscriptionManager.annualId ? "BEST VALUE" : nil
    }

    private func periodFor(_ product: Product) -> String {
        switch product.id {
        case SubscriptionManager.weeklyId: "/week"
        case SubscriptionManager.monthlyId: "/month"
        case SubscriptionManager.annualId: "/year"
        default: ""
        }
    }

    private func nameFor(_ product: Product) -> String {
        switch product.id {
        case SubscriptionManager.weeklyId: "Weekly"
        case SubscriptionManager.monthlyId: "Monthly"
        case SubscriptionManager.annualId: "Annual"
        default: product.displayName
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Close button
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.yellow)

                        Text("Go Premium")
                            .font(.system(.largeTitle, design: .rounded, weight: .black))

                        Text("Unlock all levels, unlimited simulations,\nand the Strategy Builder")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 16)

                    // Features
                    VStack(alignment: .leading, spacing: 12) {
                        featureRow(icon: "infinity", text: "Unlimited daily simulations")
                        featureRow(icon: "map.fill", text: "All campaign chapters (30+ levels)")
                        featureRow(icon: "slider.horizontal.3", text: "Custom Strategy Builder")
                        featureRow(icon: "trophy.fill", text: "Leaderboards & achievements")
                    }
                    .padding(.horizontal, 32)

                    // Pricing tiers — real products or fallback
                    if hasProducts {
                        productTiers
                    } else {
                        fallbackTierCards
                    }

                    // CTA
                    Button {
                        guard hasProducts else { return }
                        isPurchasing = true
                        let product = sortedProducts[selectedIndex]
                        Task {
                            do {
                                let success = try await subscriptionManager.purchase(product)
                                if success {
                                    appState.isPremium = true
                                    appState.save()
                                    dismiss()
                                }
                            } catch {
                                // Purchase failed or cancelled
                            }
                            isPurchasing = false
                        }
                    } label: {
                        if isPurchasing {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        } else {
                            Text("Start Free Trial")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .disabled(isPurchasing || !hasProducts)
                    .padding(.horizontal, 32)

                    // Restore purchases
                    Button {
                        isRestoring = true
                        Task {
                            await subscriptionManager.restorePurchases()
                            if subscriptionManager.isPremium {
                                appState.isPremium = true
                                appState.save()
                                dismiss()
                            }
                            isRestoring = false
                        }
                    } label: {
                        if isRestoring {
                            ProgressView()
                        } else {
                            Text("Restore Purchases")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .disabled(isRestoring)

                    // Legal
                    Text("7-day free trial, then auto-renews. Cancel anytime.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 32)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .task {
            await subscriptionManager.loadProducts()
        }
    }

    // MARK: - Real Product Tiers

    private var productTiers: some View {
        VStack(spacing: 12) {
            ForEach(sortedProducts.indices, id: \.self) { index in
                let product = sortedProducts[index]
                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        selectedIndex = index
                    }
                } label: {
                    tierCard(
                        name: nameFor(product),
                        price: product.displayPrice,
                        period: periodFor(product),
                        badge: badgeFor(product),
                        isSelected: selectedIndex == index
                    )
                }
                .foregroundStyle(.primary)
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Fallback Tiers

    private var fallbackTierCards: some View {
        VStack(spacing: 12) {
            ForEach(0..<fallbackTiers.count, id: \.self) { index in
                let tier = fallbackTiers[index]
                tierCard(
                    name: tier.name,
                    price: tier.price,
                    period: tier.period,
                    badge: tier.badge,
                    isSelected: selectedIndex == index
                )
                .opacity(0.6)
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Shared Tier Card

    private func tierCard(name: String, price: String, period: String, badge: String?, isSelected: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(name)
                        .font(.headline)
                    if let badge {
                        Text(badge)
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(.yellow, in: Capsule())
                            .foregroundStyle(.black)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(price)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Text(period)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? Color.blue.opacity(0.1) : Color(.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundStyle(.blue)
            Text(text)
                .font(.subheadline)
        }
    }
}
