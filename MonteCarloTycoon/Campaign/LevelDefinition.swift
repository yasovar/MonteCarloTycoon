import Foundation

struct LevelDefinition: Identifiable, Codable, Hashable, Sendable {
    let id: String          // e.g. "1_1"
    let chapter: Int
    let level: Int
    let title: String
    let subtitle: String
    let scenarioName: String
    let strategyPresetName: String
    let targetReturn: Double
    let passingScore: Double
    let isPremium: Bool
    let hint: String

    var scenario: MarketScenario {
        switch scenarioName {
        case "gentleBull": .gentleBull
        case "volatile": .volatile
        case "crashRecovery": .crashRecovery
        case "calmWaters": .calmWaters
        case "sideways": .sideways
        default: .gentleBull
        }
    }

    var presetStrategy: StrategyDefinition {
        switch strategyPresetName {
        case "buyAndHold": StrategyPresets.buyAndHold
        case "dipBuyer": StrategyPresets.dipBuyer
        case "profitTaker": StrategyPresets.profitTaker
        case "movingAverageTrader": StrategyPresets.movingAverageTrader
        case "cautious": StrategyPresets.cautious
        default: StrategyPresets.buyAndHold
        }
    }

    var displayNumber: String { "\(chapter).\(level)" }
}
