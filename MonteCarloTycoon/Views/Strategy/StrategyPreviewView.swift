import SwiftUI

struct StrategyPreviewView: View {
    let strategy: StrategyDefinition

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(strategy.name)
                .font(.headline)
            Text(strategy.description)
                .font(.caption)
                .foregroundStyle(.secondary)

            Divider()

            ForEach(strategy.rules) { rule in
                HStack(spacing: 8) {
                    Image(systemName: rule.condition.icon)
                        .frame(width: 20)
                        .foregroundStyle(.orange)
                    Text(rule.condition.displayName)
                        .font(.caption)
                    Image(systemName: "arrow.right")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Image(systemName: rule.action.icon)
                        .frame(width: 20)
                        .foregroundStyle(.blue)
                    Text(rule.action.displayName)
                        .font(.caption)
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
