import Foundation

enum ActionType: String, CaseIterable, Identifiable {
    case buyAll
    case sellAll
    case buyPercent
    case sellPercent

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .buyAll: "Invest all cash"
        case .sellAll: "Sell all shares"
        case .buyPercent: "Invest % of cash"
        case .sellPercent: "Sell % of shares"
        }
    }

    var icon: String {
        switch self {
        case .buyAll, .buyPercent: "arrow.up.circle.fill"
        case .sellAll, .sellPercent: "arrow.down.circle.fill"
        }
    }

    var color: String {
        switch self {
        case .buyAll, .buyPercent: "green"
        case .sellAll, .sellPercent: "red"
        }
    }

    var needsParameter: Bool {
        switch self {
        case .buyPercent, .sellPercent: true
        case .buyAll, .sellAll: false
        }
    }

    var parameterRange: ClosedRange<Double> {
        switch self {
        case .buyPercent, .sellPercent: 10...90
        default: 0...0
        }
    }

    var defaultParameter: Double {
        switch self {
        case .buyPercent, .sellPercent: 50
        default: 0
        }
    }

    func buildAction(parameter: Double) -> TradeAction {
        switch self {
        case .buyAll: .buyAll
        case .sellAll: .sellAll
        case .buyPercent: .buyPercent(parameter / 100.0)
        case .sellPercent: .sellPercent(parameter / 100.0)
        }
    }

    static func from(_ action: TradeAction) -> (type: ActionType, parameter: Double) {
        switch action {
        case .buyAll: (.buyAll, 0)
        case .sellAll: (.sellAll, 0)
        case .buyPercent(let p): (.buyPercent, p * 100)
        case .sellPercent(let p): (.sellPercent, p * 100)
        }
    }
}
