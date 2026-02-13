import SwiftUI

struct SimulationHUD: View {
    let revealProgress: Double
    let pathResults: [PathResult]
    let currentStep: Int

    // Compute profitability at current reveal day (not final)
    private var profitableAtCurrentStep: Int {
        guard currentStep > 0, !pathResults.isEmpty else { return 0 }
        let dayIndex = min(currentStep, (pathResults.first?.portfolioValues.count ?? 1) - 1)
        return pathResults.filter { result in
            guard dayIndex < result.portfolioValues.count else { return false }
            return result.portfolioValues[dayIndex] > 10_000
        }.count
    }

    private var winRateAtCurrentStep: Double {
        guard !pathResults.isEmpty, currentStep > 0 else { return 0 }
        return Double(profitableAtCurrentStep) / Double(pathResults.count)
    }

    private var avgReturnAtCurrentStep: Double {
        guard currentStep > 0, !pathResults.isEmpty else { return 0 }
        let dayIndex = min(currentStep, (pathResults.first?.portfolioValues.count ?? 1) - 1)
        var total = 0.0
        var count = 0
        for result in pathResults {
            guard dayIndex < result.portfolioValues.count else { continue }
            total += (result.portfolioValues[dayIndex] - 10_000) / 10_000
            count += 1
        }
        guard count > 0 else { return 0 }
        return total / Double(count)
    }

    var body: some View {
        HStack(spacing: 16) {
            hudItem(
                title: "DAY",
                value: "\(min(currentStep, 252))",
                icon: "calendar"
            )

            hudItem(
                title: "WIN RATE",
                value: String(format: "%.0f%%", winRateAtCurrentStep * 100),
                icon: "percent"
            )

            hudItem(
                title: "PROFITABLE",
                value: "\(profitableAtCurrentStep)/\(pathResults.count)",
                icon: "arrow.up.right"
            )

            hudItem(
                title: "AVG RETURN",
                value: String(format: "%+.1f%%", avgReturnAtCurrentStep * 100),
                icon: "chart.bar"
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
                .font(.system(.callout, design: .monospaced, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
