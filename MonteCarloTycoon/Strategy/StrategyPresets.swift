import Foundation

enum StrategyPresets {
    static let buyAndHold = StrategyDefinition(
        name: "Buy & Hold",
        description: "Buy everything on day 1 and hold forever",
        rules: [
            StrategyRule(
                condition: .dayEquals(0), action: .buyAll,
                explanation: "Go all-in immediately. In a rising market, time in the market beats timing the market."
            )
        ],
        isPreset: true
    )

    static let dipBuyer = StrategyDefinition(
        name: "The Dip Buyer",
        description: "Buy when the price drops 5% from start",
        rules: [
            StrategyRule(
                condition: .priceDropPercent(0.05), action: .buyPercent(0.5),
                explanation: "When prices dip 5%, buy some shares at a discount. Keep cash in reserve for bigger drops."
            ),
            StrategyRule(
                condition: .priceDropPercent(0.10), action: .buyAll,
                explanation: "A 10% drop is a deep discount — go all-in. Buying low is the core of 'buy the dip'."
            )
        ],
        isPreset: true
    )

    static let profitTaker = StrategyDefinition(
        name: "Take Profits",
        description: "Buy early, sell when up 15%",
        rules: [
            StrategyRule(
                condition: .dayEquals(0), action: .buyAll,
                explanation: "Start fully invested to capture gains from the beginning."
            ),
            StrategyRule(
                condition: .priceRisePercent(0.15), action: .sellAll,
                explanation: "Lock in your 15% gain before the market can take it back. Taking profits is a skill."
            )
        ],
        isPreset: true
    )

    static let movingAverageTrader = StrategyDefinition(
        name: "MA Crossover",
        description: "Buy above the moving average, sell below",
        rules: [
            StrategyRule(
                condition: .movingAverageCrossAbove, action: .buyAll,
                explanation: "Price above its average = upward momentum. Ride the trend while it's rising."
            ),
            StrategyRule(
                condition: .movingAverageCrossBelow, action: .sellAll,
                explanation: "Price below its average = momentum fading. Exit before it gets worse."
            )
        ],
        isPreset: true
    )

    static let cautious = StrategyDefinition(
        name: "Cautious Investor",
        description: "Buy half on day 1, buy more on dips, take profits at 20%",
        rules: [
            StrategyRule(
                condition: .dayEquals(0), action: .buyPercent(0.5),
                explanation: "Start with only half your cash invested. Never go all-in when the market is unpredictable."
            ),
            StrategyRule(
                condition: .priceDropPercent(0.08), action: .buyAll,
                explanation: "If prices drop 8%, buy the rest cheaper — averaging down your cost."
            ),
            StrategyRule(
                condition: .priceRisePercent(0.20), action: .sellPercent(0.5),
                explanation: "Take half your profits at 20% gain. Let the rest ride for more upside."
            )
        ],
        isPreset: true
    )

    // -- Advanced presets using new conditions --

    static let trailingStopTrader = StrategyDefinition(
        name: "Trailing Stop",
        description: "Buy early, sell if price drops 10% from its peak",
        rules: [
            StrategyRule(
                condition: .dayEquals(0), action: .buyAll,
                explanation: "Start fully invested to capture early gains."
            ),
            StrategyRule(
                condition: .trailingStopPercent(0.10), action: .sellAll,
                explanation: "If the price drops 10% from its highest point, bail out. This locks in most of your gains."
            )
        ],
        isPreset: true
    )

    static let portfolioProtector = StrategyDefinition(
        name: "Capital Shield",
        description: "Protect your portfolio from large drops",
        rules: [
            StrategyRule(
                condition: .dayEquals(0), action: .buyPercent(0.7),
                explanation: "Invest 70% immediately but keep a cash cushion for safety."
            ),
            StrategyRule(
                condition: .portfolioDropPercent(0.12), action: .sellAll,
                explanation: "If your portfolio drops 12% from its peak, sell everything to stop the bleeding."
            ),
            StrategyRule(
                condition: .priceDropPercent(0.20), action: .buyAll,
                explanation: "After a big crash, prices are cheap — go all-in for the recovery."
            )
        ],
        isPreset: true
    )

    static let momentumRider = StrategyDefinition(
        name: "Momentum Rider",
        description: "Ride trends, bail on weakness",
        rules: [
            StrategyRule(
                condition: .movingAverageCrossAbove, action: .buyAll,
                explanation: "When price crosses above its average, momentum is building — ride it."
            ),
            StrategyRule(
                condition: .consecutiveDropDays(4), action: .sellAll,
                explanation: "Four straight down days signals momentum has shifted — exit before it gets worse."
            )
        ],
        isPreset: true
    )

    static let volatilityDodger = StrategyDefinition(
        name: "Volatility Dodger",
        description: "Exit when the market gets too wild",
        rules: [
            StrategyRule(
                condition: .dayEquals(0), action: .buyAll,
                explanation: "Start fully invested in calm conditions."
            ),
            StrategyRule(
                condition: .volatilitySpike, action: .sellPercent(0.5),
                explanation: "When volatility doubles, sell half. Wild markets are dangerous."
            ),
            StrategyRule(
                condition: .trailingStopPercent(0.15), action: .sellAll,
                explanation: "If the price drops 15% from peak despite reduced exposure, sell everything."
            )
        ],
        isPreset: true
    )

    static let allIn = StrategyDefinition(
        name: "All-In Recovery",
        description: "Wait for a crash, then go all-in",
        rules: [
            StrategyRule(
                condition: .consecutiveDropDays(5), action: .buyAll,
                explanation: "Five straight down days means panic — buy when others are fearful."
            ),
            StrategyRule(
                condition: .priceRisePercent(0.15), action: .sellPercent(0.5),
                explanation: "After a 15% recovery, lock in half your gains."
            )
        ],
        isPreset: true
    )

    static let all: [StrategyDefinition] = [
        buyAndHold, dipBuyer, profitTaker, movingAverageTrader, cautious,
        trailingStopTrader, portfolioProtector, momentumRider, volatilityDodger, allIn
    ]
}
