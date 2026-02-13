import SwiftUI

struct LevelBriefingView: View {
    let level: LevelDefinition
    @EnvironmentObject private var appState: AppState

    @State private var samplePath: PricePath?
    @State private var isGenerating = false
    @State private var showScoringHelp = false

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

                // Market conditions card — plain English
                marketConditionsCard

                // Sample market preview — always visible, auto-generated
                sampleMarketSection

                // Compact mission row with help button
                missionRow

                Spacer(minLength: 24)

                // Action button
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
                .padding(.horizontal, 32)

                // Hint — below the button
                hintSection
                    .padding(.bottom, 32)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showScoringHelp = true
                } label: {
                    Image(systemName: "questionmark.circle")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .sheet(isPresented: $showScoringHelp) {
            scoringHelpSheet
        }
        .task {
            generateSamplePath()
        }
    }

    // MARK: - Market Conditions Card

    private var marketConditionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Market Conditions", systemImage: "chart.xyaxis.line")
                .font(.headline)

            // Volatility
            conditionRow(
                icon: "waveform.path",
                iconColor: .orange,
                label: "Volatility",
                descriptor: "\(volatilityLabel) (\(Int(scenario.annualVolatility * 100))%)",
                explanation: scenario.volatilityExplanation
            )

            // Trend
            conditionRow(
                icon: scenario.annualDrift >= 0 ? "arrow.up.right" : "arrow.down.right",
                iconColor: scenario.annualDrift >= 0 ? .green : .red,
                label: "Trend",
                descriptor: String(format: "%+.0f%% annual", scenario.annualDrift * 100),
                explanation: scenario.driftExplanation
            )

            // Duration
            conditionRow(
                icon: "calendar",
                iconColor: .blue,
                label: "Duration",
                descriptor: scenario.durationDescription,
                explanation: nil
            )

            // Regime phases
            if let regimeDesc = scenario.regimeDescription {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.triangle.swap")
                        .foregroundStyle(.purple)
                    Text(regimeDesc)
                        .font(.subheadline)
                        .foregroundStyle(.purple)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
            }

            // Random jump warning
            if let jumpDesc = scenario.jumpDescription {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(.orange)
                    Text(jumpDesc)
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
            }

            // Shock warning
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
    }

    private func conditionRow(icon: String, iconColor: Color, label: String, descriptor: String, explanation: String?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(iconColor)
                    .frame(width: 20)
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(descriptor)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
            }
            if let explanation {
                Text(explanation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.leading, 28)
            }
        }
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

                    // Chart — market price only (cyan)
                    SamplePathChart(path: path)
                        .padding(.horizontal, -4)

                    // Market stats row 1
                    HStack(spacing: 0) {
                        sampleStat(
                            label: "Start \u{2192} Final",
                            value: String(format: "$%.0f \u{2192} $%.0f", path.startPrice, path.finalPrice)
                        )
                        sampleStat(
                            label: "Market Return",
                            value: String(format: "%+.1f%%", path.totalReturn * 100),
                            color: path.isProfitable ? .green : .red
                        )
                        sampleStat(
                            label: "Biggest Drop from Peak",
                            value: String(format: "%.1f%%", path.maxDrawdown * 100),
                            color: .orange
                        )
                    }

                    // Market stats row 2
                    HStack(spacing: 0) {
                        sampleStat(
                            label: "Price Range",
                            value: String(format: "$%.0f \u{2013} $%.0f", path.lowPrice, path.highPrice)
                        )
                        sampleStat(
                            label: "Best Day",
                            value: String(format: "%+.1f%%", path.bestDayReturn * 100),
                            color: .green
                        )
                        sampleStat(
                            label: "Worst Day",
                            value: String(format: "%+.1f%%", path.worstDayReturn * 100),
                            color: .red
                        )
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)
            } else if isGenerating {
                ProgressView("Generating sample...")
                    .padding(.vertical, 20)
            }
        }
    }

    private func sampleStat(label: String, value: String, color: Color = .primary) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(value)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Compact Mission Row

    private var missionRow: some View {
        let targetDollars = 10_000 * (1 + level.targetReturn)
        return HStack(spacing: 12) {
            Image(systemName: "flag.fill")
                .foregroundStyle(.blue)
            VStack(alignment: .leading, spacing: 2) {
                Text("Target: \(Int(level.targetReturn * 100))% return")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Text("$10,000 \u{2192} \(formatDollars(targetDollars))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                showScoringHelp = true
            } label: {
                Text("How Scoring Works")
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }

    // MARK: - Scoring Help Sheet

    private var scoringHelpSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Starting cash
                    infoRow(icon: "banknote", label: "Starting Cash", value: "$10,000")

                    let targetDollars = 10_000 * (1 + level.targetReturn)
                    infoRow(
                        icon: "target",
                        label: "Target Return",
                        value: "\(Int(level.targetReturn * 100))% ($10,000 \u{2192} \(formatDollars(targetDollars)))"
                    )

                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("How You're Scored")
                            .font(.headline)

                        scoringCategory(
                            icon: "chart.line.uptrend.xyaxis",
                            color: .green,
                            title: "Returns (0-40 pts)",
                            detail: "Beat the target return across 500 simulated futures"
                        )
                        scoringCategory(
                            icon: "shield.lefthalf.filled",
                            color: .blue,
                            title: "Risk Control (0-30 pts)",
                            detail: "Keep your portfolio drops small — lower drawdown = more points"
                        )
                        scoringCategory(
                            icon: "target",
                            color: .purple,
                            title: "Consistency (0-30 pts)",
                            detail: "Profit in as many of the 500 futures as possible"
                        )
                    }

                    Divider()

                    starThresholdBar

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tips")
                            .font(.headline)
                        tipRow(icon: "lightbulb.fill", color: .yellow,
                               text: "Build a strategy with rules that react to market conditions")
                        tipRow(icon: "arrow.triangle.branch", color: .blue,
                               text: "Use conditions like 'Price drops 5%' paired with actions like 'Buy 50%'")
                        tipRow(icon: "shield.fill", color: .green,
                               text: "Add a trailing stop or portfolio drop rule to protect gains")
                    }
                }
                .padding(24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Scoring Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { showScoringHelp = false }
                }
            }
        }
    }

    private func tipRow(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .frame(width: 16)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Hint Section

    private var hintSection: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .font(.title3)
                .foregroundStyle(.yellow)
            VStack(alignment: .leading, spacing: 4) {
                Text("Hint")
                    .font(.subheadline.weight(.semibold))
                Text(level.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yellow.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }

    // MARK: - Helpers

    private func generateSamplePath() {
        isGenerating = true
        Task {
            let paths = await engine.generatePaths(scenario: scenario, pathCount: 1)
            samplePath = paths.first
            isGenerating = false
        }
    }

    private var volatilityLabel: String {
        switch scenario.annualVolatility {
        case ..<0.12: "Low"
        case ..<0.22: "Moderate"
        case ..<0.30: "High"
        default: "Extreme"
        }
    }

    private func formatDollars(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(Int(amount))"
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

    private func scoringCategory(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .frame(width: 16)
            Text(title)
                .font(.system(.caption, design: .rounded, weight: .semibold))
            Text("—")
                .font(.caption2)
                .foregroundStyle(.tertiary)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var starThresholdBar: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))

                    // Segments
                    HStack(spacing: 1) {
                        // Pass zone
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.4))
                            .frame(width: geo.size.width * 0.30)
                        // 2-star zone
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.yellow.opacity(0.3))
                            .frame(width: geo.size.width * 0.35)
                        // 3-star zone
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.yellow.opacity(0.5))
                            .frame(width: geo.size.width * 0.35)
                    }
                }
            }
            .frame(height: 8)

            // Labels below bar
            HStack {
                Text("0")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\u{2B50} Pass")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("\u{2B50}\u{2B50} Great")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("\u{2B50}\u{2B50}\u{2B50}")
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .font(.system(size: 9, weight: .medium, design: .rounded))
            .foregroundStyle(.secondary)
        }
    }
}
