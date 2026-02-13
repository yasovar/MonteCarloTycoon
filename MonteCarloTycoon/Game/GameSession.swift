import SwiftUI

@MainActor
final class GameSession: ObservableObject {
    let level: LevelDefinition
    let strategy: StrategyDefinition

    @Published var paths: [PricePath] = []
    @Published var pathResults: [PathResult] = []
    @Published var currentRevealStep: Int = 0
    @Published var isSimulating = false
    @Published var isComplete = false
    @Published var result: GameResult?

    private let engine = SimulationEngine()
    let totalSteps = 252  // one per trading day

    init(level: LevelDefinition, strategy: StrategyDefinition) {
        self.level = level
        self.strategy = strategy
    }

    func runSimulation() async {
        isSimulating = true
        currentRevealStep = 0

        // Generate paths off main thread
        let generatedPaths = await engine.generatePaths(
            scenario: level.scenario,
            pathCount: 500
        )
        paths = generatedPaths

        // Execute strategy on all paths
        let executor = StrategyExecutor(strategy: strategy)
        pathResults = generatedPaths.map { executor.execute(on: $0) }

        // Animate reveal
        let milestones: Set<Int> = [totalSteps / 4, totalSteps / 2, totalSteps * 3 / 4]
        for step in 1...totalSteps {
            currentRevealStep = step
            if milestones.contains(step) {
                HapticsManager.shared.lightImpact()
            }
            try? await Task.sleep(for: .milliseconds(8)) // ~120fps target, display link will throttle
        }

        // Score
        let scorer = ScoringEngine(
            targetReturn: level.targetReturn,
            passingScore: level.passingScore
        )
        let score = scorer.score(results: pathResults)

        result = GameResult(
            levelId: level.id,
            level: level,
            score: score,
            pathResults: pathResults,
            strategy: strategy,
            scenario: level.scenario
        )

        isSimulating = false
        isComplete = true
    }

    var revealProgress: Double {
        Double(currentRevealStep) / Double(totalSteps)
    }
}
