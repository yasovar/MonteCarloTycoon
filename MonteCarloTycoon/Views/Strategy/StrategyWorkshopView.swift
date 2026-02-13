import SwiftUI

struct StrategyWorkshopView: View {
    let level: LevelDefinition
    @EnvironmentObject private var appState: AppState

    @State private var rules: [StrategyRule] = []
    @State private var strategyName = "My Strategy"
    @State private var showingRuleEditor = false
    @State private var editingRuleIndex: Int?
    @State private var samplePath: PricePath?
    @State private var testPath: PricePath?
    @State private var testResult: PathResult?
    @State private var isTestRunning = false

    private let engine = SimulationEngine()

    private var isTutorial: Bool { level.isTutorial }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Tutorial banner
                if isTutorial {
                    tutorialBannerEditable
                }

                // Compact level context bar
                levelContextBar

                // Sample market chart
                sampleMarketChart

                // Preset quick-start
                presetSection

                // Rule list
                ruleListSection

                // Strategy summary
                if !rules.isEmpty {
                    strategySummary
                }

                // Test your strategy
                if !rules.isEmpty {
                    testStrategySection
                }

                Spacer(minLength: 24)

                // Coaching hint — always visible at the bottom
                coachingHint

                // RUN SIMULATION button
                Button {
                    HapticsManager.shared.mediumImpact()
                    let strategy = buildStrategy()
                    appState.navigate(to: .simulation(level, strategy))
                } label: {
                    Label("RUN SIMULATION", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(rules.isEmpty)
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Strategy Workshop")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: rules) {
            if !rules.isEmpty {
                runStrategyTest()
            } else {
                testPath = nil
                testResult = nil
            }
        }
        .sheet(isPresented: $showingRuleEditor) {
            if let index = editingRuleIndex {
                RuleEditorSheet(existingRule: rules[index]) { updatedRule in
                    rules[index] = updatedRule
                    editingRuleIndex = nil
                }
            } else {
                RuleEditorSheet { newRule in
                    HapticsManager.shared.lightImpact()
                    rules.append(newRule)
                }
            }
        }
        .onAppear {
            if isTutorial && rules.isEmpty {
                let preset = level.presetStrategy
                rules = preset.rules
                strategyName = preset.name
            }
        }
    }

    // MARK: - Tutorial Banner

    private var tutorialBannerEditable: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "graduationcap.fill")
                .font(.callout)
                .foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 4) {
                Text("Tutorial Level")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text("We've loaded a recommended strategy. Tap any rule to edit it, or try a different preset below.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.gradient, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Level Context Bar

    private var levelContextBar: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(level.scenario.name)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Text("Target: \(String(format: "%.0f%%", level.targetReturn * 100)) return")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 4) {
                Image(systemName: "waveform.path.ecg")
                    .font(.caption)
                    .foregroundStyle(.orange)
                Text(volatilityLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var volatilityLabel: String {
        switch level.scenario.annualVolatility {
        case ..<0.12: "Low Vol"
        case ..<0.22: "Med Vol"
        case ..<0.30: "High Vol"
        default: "Extreme"
        }
    }

    // MARK: - Presets

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Start")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.leading, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(StrategyPresets.all, id: \.id) { preset in
                        presetCard(preset)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func presetCard(_ preset: StrategyDefinition) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                rules = preset.rules
                strategyName = preset.name
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(preset.name)
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(.primary)
                Text("\(preset.rules.count) rule\(preset.rules.count == 1 ? "" : "s")")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(preset.description)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .frame(width: 140, alignment: .leading)
            .padding(12)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        rulesMatch(preset) ? Color.blue : Color.clear,
                        lineWidth: 2
                    )
            )
        }
    }

    private func rulesMatch(_ preset: StrategyDefinition) -> Bool {
        guard rules.count == preset.rules.count else { return false }
        return zip(rules, preset.rules).allSatisfy {
            $0.condition == $1.condition && $0.action == $1.action
        }
    }

    // MARK: - Rule List

    private var ruleListSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Rules (\(rules.count)/\(StrategyDefinition.maxRules))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                if rules.count < StrategyDefinition.maxRules {
                    Button {
                        editingRuleIndex = nil
                        showingRuleEditor = true
                    } label: {
                        Label("Add Rule", systemImage: "plus.circle.fill")
                            .font(.subheadline)
                    }
                }
            }
            .padding(.horizontal, 20)

            if rules.isEmpty {
                emptyRulesPlaceholder
            } else {
                VStack(spacing: 0) {
                    ForEach(rules.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 6) {
                            Button {
                                editingRuleIndex = index
                                showingRuleEditor = true
                            } label: {
                                HStack {
                                    Text("\(index + 1)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                        .frame(width: 24, height: 24)
                                        .background(Circle().fill(.blue))

                                    RuleCardView(rule: rules[index])

                                    Spacer()

                                    Button {
                                        let idx = index
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            _ = rules.remove(at: idx)
                                        }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.secondary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .buttonStyle(.plain)

                            if let explanation = rules[index].explanation {
                                Text(explanation)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .padding(.leading, 36)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)

                        if index < rules.count - 1 {
                            Divider().padding(.leading, 56)
                        }
                    }
                }
                .background(.background, in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 16)
            }
        }
    }

    private var emptyRulesPlaceholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("No rules yet")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Load a preset above or tap Add Rule to build your strategy.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }

    // MARK: - Strategy Summary

    private var strategySummary: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Strategy Summary", systemImage: "doc.plaintext")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(generateSummary())
                .font(.subheadline)
                .italic()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }

    private func generateSummary() -> String {
        rules.map { rule in
            "\(rule.condition.displayName) → \(rule.action.displayName)"
        }.joined(separator: ". ") + "."
    }

    // MARK: - Coaching

    private var coachingHint: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.callout)
                .foregroundStyle(.yellow)
            VStack(alignment: .leading, spacing: 4) {
                Text("Tip")
                    .font(.caption.weight(.semibold))
                Text(level.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yellow.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }

    // MARK: - Sample Market Chart

    private var sampleMarketChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Market Preview", systemImage: "waveform.path")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    generateSamplePath()
                } label: {
                    Label("New Sample", systemImage: "arrow.clockwise")
                        .font(.caption2)
                }
            }

            if let path = samplePath {
                SamplePathChart(path: path, height: 140)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .frame(height: 140)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .task {
            if samplePath == nil {
                let paths = await engine.generatePaths(scenario: level.scenario, pathCount: 1)
                samplePath = paths.first
            }
        }
    }

    private func generateSamplePath() {
        Task {
            let paths = await engine.generatePaths(scenario: level.scenario, pathCount: 1)
            samplePath = paths.first
        }
    }

    // MARK: - Test Strategy

    private var testStrategySection: some View {
        VStack(spacing: 12) {
            if let path = testPath, let result = testResult {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Test Result", systemImage: "flask")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(String(format: "%+.1f%%", result.totalReturn * 100))
                            .font(.system(.subheadline, design: .rounded, weight: .bold))
                            .foregroundStyle(result.isProfitable ? .green : .red)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                (result.isProfitable ? Color.green : Color.red).opacity(0.15),
                                in: Capsule()
                            )
                    }

                    SamplePathChart(path: path, strategyResult: result)
                        .padding(.horizontal, -4)

                    // Stats row
                    HStack(spacing: 0) {
                        testStat(
                            label: "Final Value",
                            value: String(format: "$%.0f", result.finalValue),
                            color: result.isProfitable ? .green : .red
                        )
                        testStat(
                            label: "Trades",
                            value: "\(result.trades.count)"
                        )
                        testStat(
                            label: "Max Drawdown",
                            value: String(format: "%.1f%%", result.maxDrawdown * 100),
                            color: .orange
                        )
                    }

                    Button {
                        runStrategyTest()
                    } label: {
                        Label("Try Another Path", systemImage: "arrow.clockwise")
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(isTestRunning)
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 16)
            } else if isTestRunning {
                ProgressView("Testing strategy...")
                    .padding(.vertical, 20)
            }
        }
    }

    private func testStat(label: String, value: String, color: Color = .primary) -> some View {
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

    private func runStrategyTest() {
        isTestRunning = true
        let strategy = buildStrategy()
        Task {
            let paths = await engine.generatePaths(scenario: level.scenario, pathCount: 1)
            guard let path = paths.first else {
                isTestRunning = false
                return
            }
            let executor = StrategyExecutor(strategy: strategy)
            let result = executor.execute(on: path)
            testPath = path
            testResult = result
            isTestRunning = false
        }
    }

    // MARK: - Build

    private func buildStrategy() -> StrategyDefinition {
        StrategyDefinition(
            name: strategyName,
            description: generateSummary(),
            rules: rules
        )
    }
}
