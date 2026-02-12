import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTier = 1  // default to middle (recommended)
    @Environment(\.dismiss) private var dismiss

    private let tiers: [(name: String, price: String, period: String, badge: String?)] = [
        ("Weekly", "$4.99", "/week", nil),
        ("Annual", "$29.99", "/year", "BEST VALUE"),
        ("Monthly", "$9.99", "/month", nil)
    ]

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

                    // Pricing tiers
                    VStack(spacing: 12) {
                        ForEach(0..<tiers.count, id: \.self) { index in
                            let tier = tiers[index]
                            Button {
                                withAnimation(.spring(duration: 0.3)) {
                                    selectedTier = index
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack {
                                            Text(tier.name)
                                                .font(.headline)
                                            if let badge = tier.badge {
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
                                        Text(tier.price)
                                            .font(.system(.title3, design: .rounded, weight: .bold))
                                        Text(tier.period)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(selectedTier == index ? Color.blue.opacity(0.1) : Color(.secondarySystemGroupedBackground))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(selectedTier == index ? Color.blue : Color.clear, lineWidth: 2)
                                )
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                    .padding(.horizontal, 24)

                    // CTA
                    Button {
                        // StoreKit purchase would go here
                        appState.isPremium = true
                        dismiss()
                    } label: {
                        Text("Start Free Trial")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .padding(.horizontal, 32)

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
