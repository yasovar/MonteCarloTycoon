import SwiftUI

struct SimulationView: View {
    let level: LevelDefinition
    @StateObject private var session: GameSession
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var campaignManager: CampaignManager

    init(level: LevelDefinition) {
        self.level = level
        _session = StateObject(wrappedValue: GameSession(
            level: level,
            strategy: level.presetStrategy
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 4) {
                Text(level.scenario.name)
                    .font(.headline)
                Text(level.presetStrategy.name)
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
            .padding(.horizontal, 16)
            .padding(.top, 12)

            // HUD
            SimulationHUD(
                revealProgress: session.revealProgress,
                pathResults: session.pathResults,
                currentStep: session.currentRevealStep
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)

            Spacer()

            // Action Button
            if !session.isSimulating && !session.isComplete {
                Button {
                    appState.recordSimulation()
                    Task { await session.runSimulation() }
                } label: {
                    Label("SIMULATE", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .padding(.horizontal, 32)
                .padding(.bottom, 24)
            } else if session.isSimulating {
                ProgressView(value: session.revealProgress)
                    .tint(.green)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Level \(level.displayNumber)")
        .onChange(of: session.isComplete) { _, complete in
            if complete, let result = session.result {
                campaignManager.recordCompletion(
                    levelId: level.id,
                    stars: result.score.stars
                )
                appState.navigate(to: .results(result))
            }
        }
    }
}
