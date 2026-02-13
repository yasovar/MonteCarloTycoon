import Foundation

enum ConditionType: String, CaseIterable, Identifiable {
    case dayEquals
    case priceDropPercent
    case priceRisePercent
    case priceAbove
    case priceBelow
    case movingAverageCrossAbove
    case movingAverageCrossBelow
    case trailingStopPercent
    case portfolioDropPercent
    case consecutiveDropDays
    case volatilitySpike

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dayEquals: "On specific day"
        case .priceDropPercent: "Price drops by %"
        case .priceRisePercent: "Price rises by %"
        case .priceAbove: "Price above $"
        case .priceBelow: "Price below $"
        case .movingAverageCrossAbove: "Price crosses above MA"
        case .movingAverageCrossBelow: "Price crosses below MA"
        case .trailingStopPercent: "Price drops % from peak"
        case .portfolioDropPercent: "Portfolio drops % from peak"
        case .consecutiveDropDays: "Price falls N days straight"
        case .volatilitySpike: "Volatility spike"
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

    var needsParameter: Bool {
        switch self {
        case .movingAverageCrossAbove, .movingAverageCrossBelow, .volatilitySpike: false
        default: true
        }
    }

    var parameterRange: ClosedRange<Double> {
        switch self {
        case .dayEquals: 0...252
        case .priceDropPercent, .priceRisePercent: 1...50
        case .priceAbove, .priceBelow: 50...200
        case .movingAverageCrossAbove, .movingAverageCrossBelow: 0...0
        case .trailingStopPercent: 3...30
        case .portfolioDropPercent: 5...40
        case .consecutiveDropDays: 2...10
        case .volatilitySpike: 0...0
        }
    }

    var parameterStep: Double {
        switch self {
        case .dayEquals: 1
        case .priceDropPercent, .priceRisePercent: 1
        case .priceAbove, .priceBelow: 5
        case .trailingStopPercent, .portfolioDropPercent: 1
        case .consecutiveDropDays: 1
        default: 0
        }
    }

    var parameterLabel: String {
        switch self {
        case .dayEquals: "Day"
        case .priceDropPercent, .priceRisePercent: "Percent"
        case .priceAbove, .priceBelow: "Price"
        case .trailingStopPercent: "Drop from peak"
        case .portfolioDropPercent: "Drop from peak"
        case .consecutiveDropDays: "Days"
        default: ""
        }
    }

    var parameterUnit: String {
        switch self {
        case .dayEquals, .consecutiveDropDays: ""
        case .priceDropPercent, .priceRisePercent, .trailingStopPercent, .portfolioDropPercent: "%"
        case .priceAbove, .priceBelow: "$"
        default: ""
        }
    }

    var defaultParameter: Double {
        switch self {
        case .dayEquals: 0
        case .priceDropPercent: 5
        case .priceRisePercent: 10
        case .priceAbove: 120
        case .priceBelow: 80
        case .trailingStopPercent: 10
        case .portfolioDropPercent: 15
        case .consecutiveDropDays: 3
        default: 0
        }
    }

    var explanation: String? {
        switch self {
        case .movingAverageCrossAbove:
            "Triggers when price crosses above its 20-day moving average — a bullish signal."
        case .movingAverageCrossBelow:
            "Triggers when price crosses below its 20-day moving average — a bearish signal."
        case .trailingStopPercent:
            "Triggers when the price drops a % from its highest point ever — a protective exit."
        case .portfolioDropPercent:
            "Triggers when your portfolio value drops a % from its peak — a capital protection measure."
        case .consecutiveDropDays:
            "Triggers when the price falls for several days in a row — a momentum warning sign."
        case .volatilitySpike:
            "Triggers when daily price swings suddenly double — a sign of market instability."
        default:
            nil
        }
    }

    func buildCondition(parameter: Double) -> RuleCondition {
        switch self {
        case .dayEquals: .dayEquals(Int(parameter))
        case .priceDropPercent: .priceDropPercent(parameter / 100.0)
        case .priceRisePercent: .priceRisePercent(parameter / 100.0)
        case .priceAbove: .priceAbove(parameter)
        case .priceBelow: .priceBelow(parameter)
        case .movingAverageCrossAbove: .movingAverageCrossAbove
        case .movingAverageCrossBelow: .movingAverageCrossBelow
        case .trailingStopPercent: .trailingStopPercent(parameter / 100.0)
        case .portfolioDropPercent: .portfolioDropPercent(parameter / 100.0)
        case .consecutiveDropDays: .consecutiveDropDays(Int(parameter))
        case .volatilitySpike: .volatilitySpike
        }
    }

    static func from(_ condition: RuleCondition) -> (type: ConditionType, parameter: Double) {
        switch condition {
        case .dayEquals(let d): (.dayEquals, Double(d))
        case .priceDropPercent(let p): (.priceDropPercent, p * 100)
        case .priceRisePercent(let p): (.priceRisePercent, p * 100)
        case .priceAbove(let v): (.priceAbove, v)
        case .priceBelow(let v): (.priceBelow, v)
        case .movingAverageCrossAbove: (.movingAverageCrossAbove, 0)
        case .movingAverageCrossBelow: (.movingAverageCrossBelow, 0)
        case .trailingStopPercent(let p): (.trailingStopPercent, p * 100)
        case .portfolioDropPercent(let p): (.portfolioDropPercent, p * 100)
        case .consecutiveDropDays(let d): (.consecutiveDropDays, Double(d))
        case .volatilitySpike: (.volatilitySpike, 0)
        }
    }
}
