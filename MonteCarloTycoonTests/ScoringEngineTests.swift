import Testing
@testable import MonteCarloTycoon

struct ScoringEngineTests {
    private func makePathResult(
        totalReturn: Double,
        maxDrawdown: Double = 0.1
    ) -> PathResult {
        PathResult(
            pathId: 0,
            trades: [],
            portfolioValues: [10_000, 10_000 * (1 + totalReturn)],
            finalValue: 10_000 * (1 + totalReturn),
            totalReturn: totalReturn,
            maxDrawdown: maxDrawdown
        )
    }

    @Test func perfectScoreForGreatResults() {
        let results = (0..<100).map { _ in makePathResult(totalReturn: 0.20, maxDrawdown: 0.02) }
        let scorer = ScoringEngine(targetReturn: 0.10, passingScore: 40)
        let score = scorer.score(results: results)

        #expect(score.totalScore > 85, "Should be a high score")
        #expect(score.stars == 3)
        #expect(score.passed)
    }

    @Test func zeroStarsForBadResults() {
        let results = (0..<100).map { _ in makePathResult(totalReturn: -0.30, maxDrawdown: 0.45) }
        let scorer = ScoringEngine(targetReturn: 0.10, passingScore: 40)
        let score = scorer.score(results: results)

        #expect(score.stars == 0)
        #expect(!score.passed)
    }

    @Test func winRateCalculation() {
        var results: [PathResult] = []
        for i in 0..<100 {
            let ret = i < 70 ? 0.05 : -0.05 // 70% win rate
            results.append(makePathResult(totalReturn: ret))
        }

        let scorer = ScoringEngine(targetReturn: 0.05, passingScore: 40)
        let score = scorer.score(results: results)

        #expect(abs(score.winRate - 0.7) < 0.01, "Win rate should be ~70%")
    }

    @Test func emptyResultsReturnZero() {
        let scorer = ScoringEngine(targetReturn: 0.10, passingScore: 40)
        let score = scorer.score(results: [])

        #expect(score.totalScore == 0)
        #expect(score.stars == 0)
        #expect(!score.passed)
    }

    @Test func starThresholds() {
        let scorer = ScoringEngine(targetReturn: 0.10, passingScore: 40)

        // 1 star: score >= 40
        let oneStarResults = (0..<100).map { _ in makePathResult(totalReturn: 0.04, maxDrawdown: 0.20) }
        let oneStarScore = scorer.score(results: oneStarResults)
        #expect(oneStarScore.stars >= 1)

        // 3 stars: score >= 85
        let threeStarResults = (0..<100).map { _ in makePathResult(totalReturn: 0.15, maxDrawdown: 0.02) }
        let threeStarScore = scorer.score(results: threeStarResults)
        #expect(threeStarScore.stars == 3)
    }
}
