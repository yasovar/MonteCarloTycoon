import SwiftUI

struct StrategyBuilderView: View {
    @State private var strategy: StrategyDefinition
    @Environment(\.dismiss) private var dismiss

    init(strategy: StrategyDefinition? = nil) {
        _strategy = State(initialValue: strategy ?? StrategyDefinition(
            name: "My Strategy",
            description: "Custom strategy",
            rules: []
        ))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Strategy Name") {
                    TextField("Name", text: $strategy.name)
                }

                Section("Rules (\(strategy.rules.count)/\(StrategyDefinition.maxRules))") {
                    ForEach(strategy.rules) { rule in
                        RuleCardView(rule: rule)
                    }
                    .onDelete { indices in
                        strategy.rules.remove(atOffsets: indices)
                    }

                    if strategy.rules.count < StrategyDefinition.maxRules {
                        Button {
                            let newRule = StrategyRule(
                                condition: .dayEquals(0),
                                action: .buyAll
                            )
                            strategy.rules.append(newRule)
                        } label: {
                            Label("Add Rule", systemImage: "plus.circle")
                        }
                    }
                }

                Section("Preview") {
                    ForEach(strategy.rules) { rule in
                        HStack {
                            Text("IF")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(rule.condition.displayName)
                                .font(.subheadline)
                            Image(systemName: "arrow.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(rule.action.displayName)
                                .font(.subheadline)
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Strategy Builder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { dismiss() }
                        .disabled(strategy.rules.isEmpty)
                }
            }
        }
    }
}
