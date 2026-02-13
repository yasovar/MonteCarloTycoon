import SwiftUI

struct SimulationView: View {
    let level: LevelDefinition
    let strategy: StrategyDefinition
    @StateObject private var session: GameSession
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var campaignManager: CampaignManager
    @EnvironmentObject private var achievementManager: AchievementManager

    init(level: LevelDefinition, strategy: StrategyDefinition) {
        self.level = level
        self.strategy = strategy
        _session = StateObject(wrappedValue: GameSession(
            level: level,
            strategy: strategy
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 4) {
                Text(level.scenario.name)
                    .font(.headline)
                Text(strategy.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)

            // Chart
            PathChartView(
                pathResults: session.pathResults,
                revealStep: session.currentRevealStep,
                totalSteps: session.totalSteps
            )
            .frame(maxWidth: .infinity)
            .frame(height: 400)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color(.systemGray4), lineWidth: 0.5)
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)

            // Chart legend
            HStack(spacing: 16) {
                legendItem(color: .green, label: "Profitable")
                legendItem(color: .red, label: "Losing")
                legendItem(isDashed: true, label: "Starting Value")
            }
            .padding(.top, 8)

            // HUD
            SimulationHUD(
                revealProgress: session.revealProgress,
                pathResults: session.pathResults,
                currentStep: session.currentRevealStep
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)

            Spacer()

            // Progress bar during simulation
            if session.isSimulating {
                ProgressView(value: session.revealProgress)
                    .tint(.green)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Level \(level.displayNumber)")
        .task {
            guard appState.canSimulate || level.isTutorial else {
                appState.navigate(to: .paywall)
                return
            }
            if !level.isTutorial {
                appState.recordSimulation()
            }
            HapticsManager.shared.lightImpact()
            await session.runSimulation()
        }
        .onChange(of: session.isComplete) { _, complete in
            if complete, let result = session.result {
                if result.score.passed {
                    HapticsManager.shared.success()
                } else {
                    HapticsManager.shared.error()
                }
                campaignManager.recordCompletion(
                    levelId: level.id,
                    stars: result.score.stars,
                    passed: result.score.passed,
                    score: result.score.totalScore
                )
                appState.updateStreak()
                achievementManager.evaluate(appState: appState, campaignManager: campaignManager)
                if appState.notificationsEnabled {
                    NotificationManager.shared.reschedule(appState: appState)
                }
                appState.navigate(to: .results(result))
            }
        }
    }

    private func legendItem(color: Color = .white, isDashed: Bool = false, label: String) -> some View {
        HStack(spacing: 6) {
            if isDashed {
                Rectangle()
                    .fill(Color.white.opacity(0.4))
                    .frame(width: 16, height: 1)
                    .overlay(
                        GeometryReader { geo in
                            Path { path in
                                let y = geo.size.height / 2
                                var x: CGFloat = 0
                                while x < geo.size.width {
                                    path.move(to: CGPoint(x: x, y: y))
                                    path.addLine(to: CGPoint(x: min(x + 3, geo.size.width), y: y))
                                    x += 6
                                }
                            }
                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                        }
                    )
            } else {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: 16, height: 3)
            }
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }
}
