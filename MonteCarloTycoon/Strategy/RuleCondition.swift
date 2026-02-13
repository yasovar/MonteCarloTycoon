import Foundation

enum RuleCondition: Codable, Hashable, Sendable {
    case dayEquals(Int)
    case priceDropPercent(Double)
    case priceRisePercent(Double)
    case priceAbove(Double)
    case priceBelow(Double)
    case movingAverageCrossAbove
    case movingAverageCrossBelow
    case trailingStopPercent(Double)   // price drops X% from its all-time high
    case portfolioDropPercent(Double)  // portfolio value drops X% from peak
    case consecutiveDropDays(Int)      // price falls N days in a row
    case volatilitySpike               // daily swing exceeds 2x average

    var displayName: String {
        switch self {
        case .dayEquals(let day): "On day \(day)"
        case .priceDropPercent(let pct): "Price drops \(Int(pct * 100))%"
        case .priceRisePercent(let pct): "Price rises \(Int(pct * 100))%"
        case .priceAbove(let level): "Price above $\(Int(level))"
        case .priceBelow(let level): "Price below $\(Int(level))"
        case .movingAverageCrossAbove: "Price crosses above MA"
        case .movingAverageCrossBelow: "Price crosses below MA"
        case .trailingStopPercent(let pct): "Price drops \(Int(pct * 100))% from peak"
        case .portfolioDropPercent(let pct): "Portfolio drops \(Int(pct * 100))% from peak"
        case .consecutiveDropDays(let days): "Price falls \(days) days straight"
        case .volatilitySpike: "Volatility spike detected"
        }
    }

    var icon: String {
        switch self {
        case .dayEquals: "calendar"
        case .priceDropPercent: "arrow.down.right"
        case .priceRisePercent: "arrow.up.right"
        case .priceAbove: "chevron.up"
        case .priceBelow: "chevron.down"
        case .movingAverageCrossAbove: "chart.line.uptrend.xyaxis"
        case .movingAverageCrossBelow: "chart.line.downtrend.xyaxis"
        case .trailingStopPercent: "arrow.down.to.line"
        case .portfolioDropPercent: "shield.slash"
        case .consecutiveDropDays: "chart.bar.xaxis"
        case .volatilitySpike: "bolt.fill"
        }
    }
}

enum TradeAction: Codable, Hashable, Sendable {
    case buyAll
    case sellAll
    case buyPercent(Double)
    case sellPercent(Double)

    var displayName: String {
        switch self {
        case .buyAll: "Invest all cash into shares"
        case .sellAll: "Sell all shares for cash"
        case .buyPercent(let pct): "Invest \(Int(pct * 100))% of cash"
        case .sellPercent(let pct): "Sell \(Int(pct * 100))% of shares"
        }
    }

    var icon: String {
        switch self {
        case .buyAll, .buyPercent: "arrow.up.circle.fill"
        case .sellAll, .sellPercent: "arrow.down.circle.fill"
        }
    }
}
