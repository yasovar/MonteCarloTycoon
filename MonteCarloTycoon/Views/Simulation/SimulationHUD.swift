import SwiftUI

struct SimulationHUD: View {
    let revealProgress: Double
    let pathResults: [PathResult]
    let currentStep: Int

    private var profitableCount: Int {
        guard currentStep > 0 else { return 0 }
        return pathResults.filter(\.isProfitable).count
    }

    private var winRate: Double {
        guard !pathResults.isEmpty else { return 0 }
        return Double(profitableCount) / Double(pathResults.count)
    }

    var body: some View {
        HStack(spacing: 16) {
            hudItem(
                title: "DAY",
                value: "\(min(currentStep, 252))",
                icon: "calendar"
            )

            hudItem(
                title: "PATHS",
                value: "\(pathResults.count)",
                icon: "chart.line.text.clipboard"
            )

            hudItem(
                title: "WIN RATE",
                value: String(format: "%.0f%%", winRate * 100),
                icon: "percent"
            )

            hudItem(
                title: "GREEN",
                value: "\(profitableCount)",
                icon: "arrow.up.right"
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func hudItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.title3, design: .monospaced, weight: .bold))
                .foregroundStyle(.primary)
            Text(title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
