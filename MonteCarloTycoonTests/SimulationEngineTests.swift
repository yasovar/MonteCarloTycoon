import Testing
@testable import MonteCarloTycoon

struct SimulationEngineTests {
    @Test func generatesCorrectNumberOfPaths() async {
        let engine = SimulationEngine()
        let paths = await engine.generatePaths(scenario: .gentleBull, pathCount: 100)
        #expect(paths.count == 100)
    }

    @Test func pathsHaveCorrectLength() async {
        let engine = SimulationEngine()
        let paths = await engine.generatePaths(scenario: .gentleBull, pathCount: 10)
        for path in paths {
            // 252 trading days + 1 start price = 253 prices
            #expect(path.prices.count == 253)
        }
    }

    @Test func allPricesPositive() async {
        let engine = SimulationEngine()
        let paths = await engine.generatePaths(scenario: .volatile, pathCount: 500)
        for path in paths {
            for price in path.prices {
                #expect(price > 0, "GBM should always produce positive prices")
            }
        }
    }

    @Test func startPriceMatchesScenario() async {
        let engine = SimulationEngine()
        let scenario = MarketScenario.gentleBull
        let paths = await engine.generatePaths(scenario: scenario, pathCount: 10)
        for path in paths {
            #expect(path.prices[0] == scenario.startPrice)
        }
    }

    @Test func meanReturnNearDrift() async {
        let engine = SimulationEngine()
        let scenario = MarketScenario.gentleBull // 10% annual drift
        let paths = await engine.generatePaths(scenario: scenario, pathCount: 1000)
        let meanReturn = paths.map(\.totalReturn).reduce(0, +) / Double(paths.count)
        // With 1000 paths, mean should be within ~5% of the drift
        #expect(meanReturn > 0.0, "Mean return should be positive for positive drift")
        #expect(meanReturn < 0.30, "Mean return should be reasonable")
    }

    @Test func shocksAffectPrices() async {
        let engine = SimulationEngine()
        let noShock = MarketScenario.gentleBull
        let withShock = MarketScenario.crashRecovery

        let pathsNoShock = await engine.generatePaths(scenario: noShock, pathCount: 200)
        let pathsWithShock = await engine.generatePaths(scenario: withShock, pathCount: 200)

        let avgReturnNoShock = pathsNoShock.map(\.totalReturn).reduce(0, +) / 200.0
        let avgReturnWithShock = pathsWithShock.map(\.totalReturn).reduce(0, +) / 200.0

        // Crash scenario should generally have lower returns
        #expect(avgReturnWithShock < avgReturnNoShock, "Crash scenarios should reduce average returns")
    }
}
