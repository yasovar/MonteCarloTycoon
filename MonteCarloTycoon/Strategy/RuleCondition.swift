import Foundation

enum RuleCondition: Codable, Hashable, Sendable {
    case dayEquals(Int)
    case priceDropPercent(Double)
    case priceRisePercent(Double)
    case priceAbove(Double)
    case priceBelow(Double)
    case movingAverageCrossAbove
    case movingAverageCrossBelow

    var displayName: String {
        switch self {
        case .dayEquals(let day): "On day \(day)"
        case .priceDropPercent(let pct): "Price drops \(Int(pct * 100))%"
        case .priceRisePercent(let pct): "Price rises \(Int(pct * 100))%"
        case .priceAbove(let level): "Price above $\(Int(level))"
        case .priceBelow(let level): "Price below $\(Int(level))"
        case .movingAverageCrossAbove: "Price crosses above MA"
        case .movingAverageCrossBelow: "Price crosses below MA"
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
        case .buyAll: "Buy All"
        case .sellAll: "Sell All"
        case .buyPercent(let pct): "Buy \(Int(pct * 100))%"
        case .sellPercent(let pct): "Sell \(Int(pct * 100))%"
        }
    }

    var icon: String {
        switch self {
        case .buyAll, .buyPercent: "arrow.up.circle.fill"
        case .sellAll, .sellPercent: "arrow.down.circle.fill"
        }
    }
}
