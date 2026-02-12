import SwiftUI

struct RuleCardView: View {
    let rule: StrategyRule

    var body: some View {
        HStack(spacing: 12) {
            // Condition
            VStack(alignment: .leading, spacing: 4) {
                Label("IF", systemImage: rule.condition.icon)
                    .font(.caption)
                    .foregroundStyle(.orange)
                Text(rule.condition.displayName)
                    .font(.subheadline)
            }

            Image(systemName: "arrow.right")
                .foregroundStyle(.secondary)

            // Action
            VStack(alignment: .leading, spacing: 4) {
                Label("THEN", systemImage: rule.action.icon)
                    .font(.caption)
                    .foregroundStyle(.blue)
                Text(rule.action.displayName)
                    .font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }
}
