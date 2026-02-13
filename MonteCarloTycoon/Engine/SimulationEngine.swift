import Foundation

actor SimulationEngine {
    /// Generate Monte Carlo price paths using Geometric Brownian Motion
    /// with optional regime-switching and Merton jump-diffusion.
    ///
    /// Base GBM: S(t+dt) = S(t) * exp((mu - sigma²/2) * dt + sigma * sqrt(dt) * Z)
    /// With jumps: adds compensated Poisson jump component
    /// With regimes: mu and sigma vary by day range
    func generatePaths(
        scenario: MarketScenario,
        pathCount: Int = 500
    ) -> [PricePath] {
        let dt = scenario.dt
        let days = scenario.tradingDays
        let s0 = scenario.startPrice
        let hasRegimes = scenario.regimes != nil
        let sqrtDt = sqrt(dt)

        // Pre-compute per-day drift and diffusion terms
        var dayDrift = [Double](repeating: 0, count: days)
        var dayDiffusion = [Double](repeating: 0, count: days)

        if hasRegimes {
            for day in 1...days {
                let params = scenario.parameters(forDay: day)
                dayDrift[day - 1] = (params.drift - 0.5 * params.volatility * params.volatility) * dt
                dayDiffusion[day - 1] = params.volatility * sqrtDt
            }
        } else {
            let mu = scenario.annualDrift
            let sigma = scenario.annualVolatility
            let constantDrift = (mu - 0.5 * sigma * sigma) * dt
            let constantDiffusion = sigma * sqrtDt
            for i in 0..<days {
                dayDrift[i] = constantDrift
                dayDiffusion[i] = constantDiffusion
            }
        }

        // Pre-compute jump parameters
        let hasJumps = scenario.jumpProcess != nil
        var dailyJumpProb = 0.0
        var jumpMean = 0.0
        var jumpVol = 0.0
        var jumpDriftCompensation = 0.0

        if let jp = scenario.jumpProcess {
            dailyJumpProb = jp.annualArrivalRate * dt
            jumpMean = jp.meanJumpSize
            jumpVol = jp.jumpVolatility
            // Drift compensation: subtract lambda * (E[e^J] - 1) * dt
            // so the expected return remains equal to the stated drift
            let expectedJumpMultiplier = exp(jumpMean + 0.5 * jumpVol * jumpVol) - 1.0
            jumpDriftCompensation = jp.annualArrivalRate * expectedJumpMultiplier * dt
        }

        // Pre-index shocks by day for O(1) lookup
        var shockMap: [Int: Double] = [:]
        for shock in scenario.shocks {
            shockMap[shock.day] = shock.magnitude
        }

        var paths: [PricePath] = []
        paths.reserveCapacity(pathCount)

        for i in 0..<pathCount {
            var prices = [Double]()
            prices.reserveCapacity(days + 1)
            prices.append(s0)

            var currentPrice = s0
            for day in 1...days {
                let idx = day - 1
                let z = boxMullerNormal()
                var logReturn = dayDrift[idx] + dayDiffusion[idx] * z

                // Subtract jump drift compensation to preserve expected return
                if hasJumps {
                    logReturn -= jumpDriftCompensation

                    // Bernoulli trial for jump event
                    if Double.random(in: 0.0..<1.0) < dailyJumpProb {
                        let zJump = boxMullerNormal()
                        logReturn += jumpMean + jumpVol * zJump
                    }
                }

                // Apply deterministic shock if one exists on this day
                if let shockMag = shockMap[day] {
                    logReturn += shockMag
                }

                currentPrice = currentPrice * exp(logReturn)
                prices.append(currentPrice)
            }

            paths.append(PricePath(id: i, prices: prices))
        }

        return paths
    }

    /// Box-Muller transform: generate standard normal random variable
    private func boxMullerNormal() -> Double {
        let u1 = Double.random(in: Double.leastNonzeroMagnitude...1.0)
        let u2 = Double.random(in: 0.0...1.0)
        return sqrt(-2.0 * log(u1)) * cos(2.0 * .pi * u2)
    }
}
