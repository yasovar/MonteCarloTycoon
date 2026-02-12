import Foundation

actor SimulationEngine {
    /// Generate Monte Carlo price paths using Geometric Brownian Motion
    /// S(t+dt) = S(t) * exp((mu - sigma²/2) * dt + sigma * sqrt(dt) * Z)
    func generatePaths(
        scenario: MarketScenario,
        pathCount: Int = 500
    ) -> [PricePath] {
        let dt = scenario.dt
        let mu = scenario.annualDrift
        let sigma = scenario.annualVolatility
        let days = scenario.tradingDays
        let s0 = scenario.startPrice

        let driftTerm = (mu - 0.5 * sigma * sigma) * dt
        let diffusionTerm = sigma * sqrt(dt)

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
                let z = boxMullerNormal()
                var logReturn = driftTerm + diffusionTerm * z

                // Apply shock if one exists on this day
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
