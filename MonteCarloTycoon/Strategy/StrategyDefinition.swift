import Foundation

struct StrategyDefinition: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var description: String
    var rules: [StrategyRule]
    var isPreset: Bool

    init(name: String, description: String, rules: [StrategyRule], isPreset: Bool = false) {
        self.id = UUID()
        self.name = name
        self.description = description
        self.rules = rules
        self.isPreset = isPreset
    }

    static let maxRules = 5
}
