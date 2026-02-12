import Foundation

struct StrategyRule: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var condition: RuleCondition
    var action: TradeAction

    init(condition: RuleCondition, action: TradeAction) {
        self.id = UUID()
        self.condition = condition
        self.action = action
    }
}
