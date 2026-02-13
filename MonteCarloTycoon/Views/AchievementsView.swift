import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var achievementManager: AchievementManager

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Progress header
                VStack(spacing: 8) {
                    Text("\(achievementManager.unlockedCount)/\(achievementManager.totalCount)")
                        .font(.system(.title, design: .rounded, weight: .bold))
                    Text("Achievements Unlocked")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ProgressView(
                        value: Double(achievementManager.unlockedCount),
                        total: Double(achievementManager.totalCount)
                    )
                    .tint(.yellow)
                    .padding(.horizontal, 48)
                }
                .padding(.top, 24)

                // Badge grid
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(AchievementDefinition.all, id: \.id) { definition in
                        let unlocked = achievementManager.unlockedAchievements.contains(definition.id)
                        achievementCard(definition: definition, unlocked: unlocked)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func achievementCard(definition: AchievementDefinition, unlocked: Bool) -> some View {
        VStack(spacing: 8) {
            Image(systemName: definition.icon)
                .font(.system(size: 28))
                .foregroundStyle(unlocked ? definition.color : .gray)
            Text(definition.title)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .multilineTextAlignment(.center)
            Text(definition.description)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .opacity(unlocked ? 1 : 0.5)
    }
}
