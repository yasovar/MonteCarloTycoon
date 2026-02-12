import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var campaignManager: CampaignManager

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Logo / Title
            VStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 64))
                    .foregroundStyle(.blue)
                    .symbolEffect(.pulse, isActive: true)

                Text("Monte Carlo")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                Text("TYCOON")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .tracking(8)
            }

            Spacer()

            // Menu buttons
            VStack(spacing: 14) {
                menuButton(title: "Campaign", icon: "map.fill", color: .blue) {
                    appState.navigate(to: .campaign)
                }

                menuButton(title: "Quick Sim", icon: "bolt.fill", color: .orange) {
                    // Launch first unlocked level directly
                    if let firstLevel = campaignManager.levels.first {
                        appState.navigate(to: .simulation(firstLevel))
                    }
                }

                if !appState.isPremium {
                    menuButton(title: "Go Premium", icon: "crown.fill", color: .yellow) {
                        appState.navigate(to: .paywall)
                    }
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            // Daily sims counter
            if !appState.isPremium {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.caption2)
                    Text("\(appState.dailyFreeSimLimit - appState.dailySimsUsed) free sims remaining today")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                .padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private func menuButton(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(.headline, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
        }
        .buttonStyle(.borderedProminent)
        .tint(color)
    }
}
