import SwiftUI

struct AchievementToast: View {
    let achievementId: AchievementId

    private var definition: AchievementDefinition {
        AchievementDefinition.definition(for: achievementId)
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: definition.icon)
                .font(.title3)
                .foregroundStyle(definition.color)

            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked!")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text(definition.title)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
