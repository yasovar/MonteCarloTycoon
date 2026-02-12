import Foundation

struct SimulationScore: Sendable {
    let returnScore: Double    // 0-40
    let riskScore: Double      // 0-30
    let consistencyScore: Double // 0-30
    let totalScore: Double     // 0-100
    let stars: Int             // 1-3
    let passed: Bool

    let medianReturn: Double
    let averageMaxDrawdown: Double
    let winRate: Double
}

struct ScoringEngine: Sendable {
    let targetReturn: Double // from level definition
    let passingScore: Double // minimum score to pass

    func score(results: [PathResult]) -> SimulationScore {
        guard !results.isEmpty else {
            return SimulationScore(
                returnScore: 0, riskScore: 0, consistencyScore: 0,
                totalScore: 0, stars: 0, passed: false,
                medianReturn: 0, averageMaxDrawdown: 0, winRate: 0
            )
        }

        // Median return
        let sortedReturns = results.map(\.totalReturn).sorted()
        let medianReturn = sortedReturns[sortedReturns.count / 2]

        // Average max drawdown
        let avgDrawdown = results.map(\.maxDrawdown).reduce(0, +) / Double(results.count)

        // Win rate
        let winCount = results.filter(\.isProfitable).count
        let winRate = Double(winCount) / Double(results.count)

        // Return Score (0-40): how well median return meets target
        let returnRatio = targetReturn > 0 ? medianReturn / targetReturn : (medianReturn > 0 ? 1.0 : 0.0)
        let returnScore = min(40.0, max(0.0, returnRatio * 40.0))

        // Risk Score (0-30): lower drawdown = better
        // 0% drawdown = 30, 50%+ drawdown = 0
        let riskScore = max(0.0, 30.0 * (1.0 - avgDrawdown / 0.5))

        // Consistency Score (0-30): higher win rate = better
        let consistencyScore = winRate * 30.0

        let totalScore = returnScore + riskScore + consistencyScore

        let stars: Int
        if totalScore >= 85 { stars = 3 }
        else if totalScore >= 65 { stars = 2 }
        else if totalScore >= 40 { stars = 1 }
        else { stars = 0 }

        return SimulationScore(
            returnScore: returnScore,
            riskScore: riskScore,
            consistencyScore: consistencyScore,
            totalScore: totalScore,
            stars: stars,
            passed: totalScore >= passingScore,
            medianReturn: medianReturn,
            averageMaxDrawdown: avgDrawdown,
            winRate: winRate
        )
    }
}
