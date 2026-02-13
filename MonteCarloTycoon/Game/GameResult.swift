import Foundation

struct GameResult: Hashable, Sendable {
    let levelId: String
    let level: LevelDefinition
    let score: SimulationScore
    let pathResults: [PathResult]
    let strategy: StrategyDefinition
    let scenario: MarketScenario

    var profitableCount: Int { pathResults.filter(\.isProfitable).count }
    var totalPaths: Int { pathResults.count }
    var winRatePercent: String {
        String(format: "%.0f%%", score.winRate * 100)
    }
    var medianReturnPercent: String {
        String(format: "%+.1f%%", score.medianReturn * 100)
    }

    // Hashable conformance (use levelId + score)
    func hash(into hasher: inout Hasher) {
        hasher.combine(levelId)
        hasher.combine(score.totalScore)
    }

    static func == (lhs: GameResult, rhs: GameResult) -> Bool {
        lhs.levelId == rhs.levelId && lhs.score.totalScore == rhs.score.totalScore
    }
}
