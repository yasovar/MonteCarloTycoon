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
    let isTutorial: Bool

    var scenario: MarketScenario {
        switch scenarioName {
        case "gentleBull": .gentleBull
        case "volatile": .volatile
        case "crashRecovery": .crashRecovery
        case "calmWaters": .calmWaters
        case "sideways": .sideways
        case "bearMarket": .bearMarket
        case "doubleDip": .doubleDip
        case "bubbleBurst": .bubbleBurst
        case "meltUp": .meltUp
        case "flashCrash": .flashCrash
        case "whipsaw": .whipsaw
        case "slowBleed": .slowBleed
        case "rollerCoaster": .rollerCoaster
        case "blackSwan": .blackSwan
        case "longBull": .longBull
        case "regimeShift": .regimeShift
        case "jumpZone": .jumpZone
        case "perfectStorm": .perfectStormScenario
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
        case "trailingStopTrader": StrategyPresets.trailingStopTrader
        case "portfolioProtector": StrategyPresets.portfolioProtector
        case "momentumRider": StrategyPresets.momentumRider
        case "volatilityDodger": StrategyPresets.volatilityDodger
        case "allIn": StrategyPresets.allIn
        default: StrategyPresets.buyAndHold
        }
    }

    var displayNumber: String { "\(chapter).\(level)" }
}
