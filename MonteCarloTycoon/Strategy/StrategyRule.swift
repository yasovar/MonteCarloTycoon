import Foundation

struct StrategyRule: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var condition: RuleCondition
    var action: TradeAction
    var explanation: String?

    init(condition: RuleCondition, action: TradeAction, explanation: String? = nil) {
        self.id = UUID()
        self.condition = condition
        self.action = action
        self.explanation = explanation
    }
}
