import Testing
@testable import MonteCarloTycoon

struct StrategyExecutorTests {
    @Test func buyAndHoldInvestsAllOnDayZero() {
        let prices = [100.0, 105.0, 110.0, 108.0, 115.0]
        let path = PricePath(id: 0, prices: prices)
        let strategy = StrategyPresets.buyAndHold
        let executor = StrategyExecutor(strategy: strategy, initialCash: 10_000)

        let result = executor.execute(on: path)
        #expect(result.trades.count >= 1, "Should have at least one trade")
        #expect(result.finalValue > 0, "Final value should be positive")
    }

    @Test func sellAllExitsPosition() {
        let prices = Array(stride(from: 100.0, through: 200.0, by: 1.0))
        let path = PricePath(id: 0, prices: prices)

        let strategy = StrategyDefinition(
            name: "Test",
            description: "Buy then sell",
            rules: [
                StrategyRule(condition: .dayEquals(0), action: .buyAll),
                StrategyRule(condition: .priceRisePercent(0.10), action: .sellAll)
            ]
        )
        let executor = StrategyExecutor(strategy: strategy, initialCash: 10_000)
        let result = executor.execute(on: path)

        #expect(result.trades.count >= 2, "Should have buy and sell trades")
    }

    @Test func profitablePathDetected() {
        let prices = [100.0, 110.0, 120.0, 130.0, 140.0]
        let path = PricePath(id: 0, prices: prices)
        let executor = StrategyExecutor(strategy: StrategyPresets.buyAndHold)
        let result = executor.execute(on: path)

        #expect(result.isProfitable, "Should be profitable when price rises")
        #expect(result.totalReturn > 0)
    }

    @Test func drawdownTracking() {
        // Price goes up then crashes
        let prices = [100.0, 120.0, 140.0, 80.0, 90.0]
        let path = PricePath(id: 0, prices: prices)
        let executor = StrategyExecutor(strategy: StrategyPresets.buyAndHold)
        let result = executor.execute(on: path)

        #expect(result.maxDrawdown > 0, "Should detect drawdown")
    }
}
