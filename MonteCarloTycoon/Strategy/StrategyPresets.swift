import Foundation

enum StrategyPresets {
    static let buyAndHold = StrategyDefinition(
        name: "Buy & Hold",
        description: "Buy everything on day 1 and hold forever",
        rules: [
            StrategyRule(condition: .dayEquals(0), action: .buyAll)
        ],
        isPreset: true
    )

    static let dipBuyer = StrategyDefinition(
        name: "The Dip Buyer",
        description: "Buy when the price drops 5% from start",
        rules: [
            StrategyRule(condition: .priceDropPercent(0.05), action: .buyPercent(0.5)),
            StrategyRule(condition: .priceDropPercent(0.10), action: .buyAll)
        ],
        isPreset: true
    )

    static let profitTaker = StrategyDefinition(
        name: "Take Profits",
        description: "Buy early, sell when up 15%",
        rules: [
            StrategyRule(condition: .dayEquals(0), action: .buyAll),
            StrategyRule(condition: .priceRisePercent(0.15), action: .sellAll)
        ],
        isPreset: true
    )

    static let movingAverageTrader = StrategyDefinition(
        name: "MA Crossover",
        description: "Buy above the moving average, sell below",
        rules: [
            StrategyRule(condition: .movingAverageCrossAbove, action: .buyAll),
            StrategyRule(condition: .movingAverageCrossBelow, action: .sellAll)
        ],
        isPreset: true
    )

    static let cautious = StrategyDefinition(
        name: "Cautious Investor",
        description: "Buy half on day 1, buy more on dips, take profits at 20%",
        rules: [
            StrategyRule(condition: .dayEquals(0), action: .buyPercent(0.5)),
            StrategyRule(condition: .priceDropPercent(0.08), action: .buyAll),
            StrategyRule(condition: .priceRisePercent(0.20), action: .sellPercent(0.5))
        ],
        isPreset: true
    )

    static let all: [StrategyDefinition] = [
        buyAndHold, dipBuyer, profitTaker, movingAverageTrader, cautious
    ]
}
