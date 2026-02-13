import Foundation

struct SimulationScore: Sendable {
    let returnScore: Double    // 0-40
    let riskScore: Double      // 0-30
    let consistencyScore: Double // 0-30
    let totalScore: Double     // 0-100
    let stars: Int             // 0-3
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

        // ── Return Score (0-40) ──
        // How well did you beat the target?
        // Works for positive, negative, AND zero targets.
        //
        // normalizedPerf: 0 = total miss, 1.0 = met target, 2.0 = doubled target
        // Scoring curve:
        //   Below target:  0-30 pts, steep ramp (pow 1.5 — drama near threshold)
        //   At target:     30 pts (solid, but room for excellence)
        //   Above target:  30-40 pts (bonus, diminishing returns)
        //   2x+ target:    40 pts (capped)

        let normalizedPerf: Double
        if abs(targetReturn) < 0.005 {
            // Near-zero target: positive return = beating it
            normalizedPerf = medianReturn >= 0 ? 1.0 + medianReturn * 10 : medianReturn * 10
        } else if targetReturn < 0 {
            // Negative target (bear markets): losing LESS = beating the target
            // Target -5%, got -3% → 1 + (-3-(-5))/5 = 1.4 (beat it!)
            // Target -5%, got -8% → 1 + (-8-(-5))/5 = 0.4 (missed)
            normalizedPerf = 1.0 + (medianReturn - targetReturn) / abs(targetReturn)
        } else {
            // Positive target: simple ratio
            normalizedPerf = medianReturn / targetReturn
        }

        let returnScore: Double
        if normalizedPerf >= 2.0 {
            returnScore = 40.0
        } else if normalizedPerf >= 1.0 {
            // Met to crushed: 30-40, linear bonus
            returnScore = 30.0 + 10.0 * (normalizedPerf - 1.0)
        } else if normalizedPerf > 0.0 {
            // Below target: 0-30, pow(1.5) creates a steep ramp near the target
            // 90% of target → 25.6, 50% → 10.6, 25% → 3.75
            returnScore = 30.0 * pow(normalizedPerf, 1.5)
        } else {
            returnScore = 0.0
        }

        // ── Risk Score (0-30) ──
        // Non-linear: rewards low drawdown disproportionately.
        // pow(1.5) means small drawdowns score high, big drawdowns crash toward 0.
        //   0% DD → 30,  10% DD → 21.5,  20% DD → 13.9
        //  25% DD → 10.6,  40% DD → 2.7,  50%+ DD → 0
        let riskScore = 30.0 * pow(max(0, 1.0 - avgDrawdown / 0.5), 1.5)

        // ── Consistency Score (0-30) ──
        // Slightly non-linear: harder to score with low win rates.
        // pow(1.2) punishes <50% win rates and compresses the top.
        //  50% WR → 13.1,  70% WR → 19.3,  90% WR → 26.6
        let consistencyScore = 30.0 * pow(winRate, 1.2)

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
