import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var campaignManager: CampaignManager

    /// Deterministic daily challenge level based on today's date
    private var dailyChallengeLevel: LevelDefinition? {
        let nonTutorialLevels = campaignManager.levels.filter { !$0.isTutorial }
        guard !nonTutorialLevels.isEmpty else { return nil }

        // DJB2 hash for deterministic daily selection (String.hashValue is NOT stable across launches)
        let today = AppState.todayString()
        var hash: UInt64 = 5381
        for byte in today.utf8 {
            hash = ((hash &<< 5) &+ hash) &+ UInt64(byte)
        }
        let index = Int(hash % UInt64(nonTutorialLevels.count))
        return nonTutorialLevels[index]
    }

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

            // Streak badge
            if appState.currentStreak > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("\(appState.currentStreak) day streak")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    if appState.currentStreak >= appState.longestStreak && appState.currentStreak > 1 {
                        Text("BEST!")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.orange, in: Capsule())
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.1), in: Capsule())
                .padding(.top, 12)
            }

            Spacer()

            // Menu buttons
            VStack(spacing: 14) {
                menuButton(title: "Campaign", icon: "map.fill", color: .blue) {
                    appState.navigate(to: .campaign)
                }

                menuButton(title: "Achievements", icon: "trophy.fill", color: .yellow) {
                    appState.navigate(to: .achievements)
                }

                // Daily Challenge Card
                if let challengeLevel = dailyChallengeLevel {
                    Button {
                        appState.navigate(to: .levelBriefing(challengeLevel))
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "calendar.badge.clock")
                                .font(.system(size: 28))
                                .foregroundStyle(.purple)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("Daily Challenge")
                                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                                    if campaignManager.completedLevels[challengeLevel.id] != nil {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption)
                                            .foregroundStyle(.green)
                                    }
                                }
                                Text(challengeLevel.title)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.purple.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }

                menuButton(title: "Quick Sim", icon: "bolt.fill", color: .orange) {
                    // Launch first unlocked level directly
                    if let firstLevel = campaignManager.levels.first {
                        appState.navigate(to: .levelBriefing(firstLevel))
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
                    Text("\(max(0, appState.dailyFreeSimLimit - appState.dailySimsUsed)) free sims remaining today")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                .padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    appState.navigate(to: .settings)
                } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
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
