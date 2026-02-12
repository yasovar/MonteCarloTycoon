import SwiftUI

struct LevelBriefingView: View {
    let level: LevelDefinition
    @EnvironmentObject private var appState: AppState

    @State private var samplePath: PricePath?
    @State private var isGenerating = false

    private var scenario: MarketScenario { level.scenario }
    private let engine = SimulationEngine()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Level header
                VStack(spacing: 8) {
                    Text("Level \(level.displayNumber)")
                        .font(.system(.largeTitle, design: .rounded, weight: .black))
                    Text(level.title)
                        .font(.title2)
                    Text(level.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 32)

                // Market scenario card
                VStack(alignment: .leading, spacing: 16) {
                    Label("Market Conditions", systemImage: "chart.xyaxis.line")
                        .font(.headline)

                    scenarioBar(label: "Volatility", value: volatilityNormalized, color: .orange, descriptor: volatilityLabel)
                    scenarioBar(label: "Drift", value: driftNormalized, color: driftColor, descriptor: driftLabel)
                    scenarioBar(label: "Duration", value: Double(scenario.tradingDays) / 252.0, color: .blue, descriptor: "\(scenario.tradingDays) days")

                    if !scenario.shocks.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.red)
                            Text("Market shock on day \(scenario.shocks.first!.day)")
                                .font(.subheadline)
                                .foregroundStyle(.red)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)

                // Sample market preview
                sampleMarketSection

                // Target info
                VStack(spacing: 12) {
                    infoRow(icon: "target", label: "Target Return", value: String(format: "%.0f%%", level.targetReturn * 100))
                    infoRow(icon: "star", label: "Pass Score", value: "\(Int(level.passingScore))")
                }
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)

                // Hint
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.yellow)
                    Text(level.hint)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
                .background(Color.yellow.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)

                Spacer(minLength: 24)

                // Action buttons
                VStack(spacing: 12) {
                    Button {
                        appState.navigate(to: .strategyWorkshop(level))
                    } label: {
                        Label("BUILD YOUR STRATEGY", systemImage: "wrench.and.screwdriver")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)

                    Button {
                        appState.navigate(to: .simulation(level, level.presetStrategy))
                    } label: {
                        Label("Use Suggested: \(level.presetStrategy.name)", systemImage: "bolt.fill")
                            .font(.subheadline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sample Market Preview

    private var sampleMarketSection: some View {
        VStack(spacing: 12) {
            if let path = samplePath {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Sample Market", systemImage: "waveform.path")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button {
                            generateSamplePath()
                        } label: {
                            Label("New Sample", systemImage: "arrow.clockwise")
                                .font(.caption)
                        }
                        .disabled(isGenerating)
                    }

                    SamplePathChart(path: path)
                        .padding(.horizontal, -4)

                    // Stats row
                    HStack(spacing: 0) {
                        sampleStat(
                            label: "Final Price",
                            value: String(format: "$%.0f", path.finalPrice)
                        )
                        sampleStat(
                            label: "Return",
                            value: String(format: "%+.1f%%", path.totalReturn * 100),
                            color: path.isProfitable ? .green : .red
                        )
                        sampleStat(
                            label: "Max Drawdown",
                            value: String(format: "%.1f%%", path.maxDrawdown * 100),
                            color: .orange
                        )
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)
            } else {
                Button {
                    generateSamplePath()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "eye")
                        Text("See This Market")
                            .font(.subheadline.weight(.medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(.blue)
                .disabled(isGenerating)
                .padding(.horizontal, 24)
            }
        }
    }

    private func sampleStat(label: String, value: String, color: Color = .primary) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
    }

    private func generateSamplePath() {
        isGenerating = true
        Task {
            let paths = await engine.generatePaths(scenario: scenario, pathCount: 1)
            samplePath = paths.first
            isGenerating = false
        }
    }

    // MARK: - Scenario Helpers

    private var volatilityNormalized: Double {
        min(scenario.annualVolatility / 0.40, 1.0)
    }

    private var volatilityLabel: String {
        switch scenario.annualVolatility {
        case ..<0.12: "Low"
        case ..<0.22: "Moderate"
        case ..<0.30: "High"
        default: "Extreme"
        }
    }

    private var driftNormalized: Double {
        (scenario.annualDrift + 0.10) / 0.30 // maps -10%..+20% to 0..1
    }

    private var driftColor: Color {
        scenario.annualDrift >= 0 ? .green : .red
    }

    private var driftLabel: String {
        String(format: "%+.0f%% annual", scenario.annualDrift * 100)
    }

    // MARK: - Subviews

    private func scenarioBar(label: String, value: Double, color: Color, descriptor: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(descriptor)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.15))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * max(0.05, min(value, 1.0)))
                }
            }
            .frame(height: 8)
        }
    }

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
        }
    }
}
