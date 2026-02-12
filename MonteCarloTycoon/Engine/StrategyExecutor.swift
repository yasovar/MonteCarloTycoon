import Foundation

struct TradeRecord: Sendable {
    let day: Int
    let action: TradeAction
    let price: Double
    let shares: Double
    let portfolioValue: Double
}

struct PathResult: Sendable {
    let pathId: Int
    let trades: [TradeRecord]
    let portfolioValues: [Double] // value at each day
    let finalValue: Double
    let totalReturn: Double
    let maxDrawdown: Double
    var isProfitable: Bool { totalReturn > 0 }
}

struct StrategyExecutor: Sendable {
    let strategy: StrategyDefinition
    let initialCash: Double

    init(strategy: StrategyDefinition, initialCash: Double = 10_000) {
        self.strategy = strategy
        self.initialCash = initialCash
    }

    func execute(on path: PricePath) -> PathResult {
        var cash = initialCash
        var shares: Double = 0
        var trades: [TradeRecord] = []
        var portfolioValues: [Double] = []
        var peakValue = initialCash
        var maxDD = 0.0

        // Simple moving average buffer
        let maWindow = 20

        for (day, price) in path.prices.enumerated() {
            let currentValue = cash + shares * price

            // Track drawdown
            if currentValue > peakValue { peakValue = currentValue }
            let dd = (peakValue - currentValue) / peakValue
            if dd > maxDD { maxDD = dd }

            // Evaluate each rule
            for rule in strategy.rules {
                let triggered = evaluateCondition(
                    rule.condition,
                    day: day,
                    price: price,
                    prices: path.prices,
                    maWindow: maWindow
                )

                if triggered {
                    let trade = executeTrade(
                        action: rule.action,
                        price: price,
                        day: day,
                        cash: &cash,
                        shares: &shares
                    )
                    if let trade { trades.append(trade) }
                }
            }

            portfolioValues.append(cash + shares * price)
        }

        let finalValue = cash + shares * path.prices.last!
        let totalReturn = (finalValue - initialCash) / initialCash

        return PathResult(
            pathId: path.id,
            trades: trades,
            portfolioValues: portfolioValues,
            finalValue: finalValue,
            totalReturn: totalReturn,
            maxDrawdown: maxDD
        )
    }

    private func evaluateCondition(
        _ condition: RuleCondition,
        day: Int,
        price: Double,
        prices: [Double],
        maWindow: Int
    ) -> Bool {
        switch condition {
        case .dayEquals(let targetDay):
            return day == targetDay

        case .priceDropPercent(let threshold):
            guard day > 0 else { return false }
            let dropFromStart = (prices[0] - price) / prices[0]
            return dropFromStart >= threshold

        case .priceRisePercent(let threshold):
            guard day > 0 else { return false }
            let riseFromStart = (price - prices[0]) / prices[0]
            return riseFromStart >= threshold

        case .priceAbove(let level):
            return price > level

        case .priceBelow(let level):
            return price < level

        case .movingAverageCrossAbove:
            guard day >= maWindow else { return false }
            let ma = calculateMA(prices: prices, endDay: day, window: maWindow)
            let prevMA = calculateMA(prices: prices, endDay: day - 1, window: maWindow)
            return prices[day - 1] <= prevMA && price > ma

        case .movingAverageCrossBelow:
            guard day >= maWindow else { return false }
            let ma = calculateMA(prices: prices, endDay: day, window: maWindow)
            let prevMA = calculateMA(prices: prices, endDay: day - 1, window: maWindow)
            return prices[day - 1] >= prevMA && price < ma
        }
    }

    private func calculateMA(prices: [Double], endDay: Int, window: Int) -> Double {
        let startDay = max(0, endDay - window + 1)
        let slice = prices[startDay...endDay]
        return slice.reduce(0, +) / Double(slice.count)
    }

    private func executeTrade(
        action: TradeAction,
        price: Double,
        day: Int,
        cash: inout Double,
        shares: inout Double
    ) -> TradeRecord? {
        guard price > 0 else { return nil }

        switch action {
        case .buyAll:
            guard cash > 0 else { return nil }
            let sharesToBuy = cash / price
            shares += sharesToBuy
            cash = 0
            return TradeRecord(
                day: day, action: action, price: price,
                shares: sharesToBuy, portfolioValue: shares * price
            )

        case .sellAll:
            guard shares > 0 else { return nil }
            let sharesToSell = shares
            cash += sharesToSell * price
            shares = 0
            return TradeRecord(
                day: day, action: action, price: price,
                shares: sharesToSell, portfolioValue: cash
            )

        case .buyPercent(let pct):
            let amount = cash * min(pct, 1.0)
            guard amount > 0 else { return nil }
            let sharesToBuy = amount / price
            shares += sharesToBuy
            cash -= amount
            return TradeRecord(
                day: day, action: action, price: price,
                shares: sharesToBuy, portfolioValue: cash + shares * price
            )

        case .sellPercent(let pct):
            let sharesToSell = shares * min(pct, 1.0)
            guard sharesToSell > 0 else { return nil }
            cash += sharesToSell * price
            shares -= sharesToSell
            return TradeRecord(
                day: day, action: action, price: price,
                shares: sharesToSell, portfolioValue: cash + shares * price
            )
        }
    }
}
