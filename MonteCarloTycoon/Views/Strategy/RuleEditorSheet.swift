import SwiftUI

struct RuleEditorSheet: View {
    let existingRule: StrategyRule?
    let onSave: (StrategyRule) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var conditionType: ConditionType
    @State private var conditionParam: Double
    @State private var actionType: ActionType
    @State private var actionParam: Double

    init(existingRule: StrategyRule? = nil, onSave: @escaping (StrategyRule) -> Void) {
        self.existingRule = existingRule
        self.onSave = onSave

        if let rule = existingRule {
            let cond = ConditionType.from(rule.condition)
            let act = ActionType.from(rule.action)
            _conditionType = State(initialValue: cond.type)
            _conditionParam = State(initialValue: cond.parameter)
            _actionType = State(initialValue: act.type)
            _actionParam = State(initialValue: act.parameter)
        } else {
            _conditionType = State(initialValue: .dayEquals)
            _conditionParam = State(initialValue: 0)
            _actionType = State(initialValue: .buyAll)
            _actionParam = State(initialValue: 50)
        }
    }

    private var builtCondition: RuleCondition {
        conditionType.buildCondition(parameter: conditionParam)
    }

    private var builtAction: TradeAction {
        actionType.buildAction(parameter: actionParam)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Live preview
                    previewCard
                        .padding(.top, 16)

                    // IF section
                    conditionSection

                    // THEN section
                    actionSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(existingRule == nil ? "Add Rule" : "Edit Rule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(existingRule == nil ? "Add Rule" : "Save") {
                        let rule = StrategyRule(
                            condition: builtCondition,
                            action: builtAction
                        )
                        onSave(rule)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Live Preview

    private var previewCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label("IF", systemImage: builtCondition.icon)
                    .font(.caption)
                    .foregroundStyle(.orange)
                Text(builtCondition.displayName)
                    .font(.subheadline)
            }

            Image(systemName: "arrow.right")
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Label("THEN", systemImage: builtAction.icon)
                    .font(.caption)
                    .foregroundStyle(.blue)
                Text(builtAction.displayName)
                    .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Condition Section

    private var conditionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("IF", systemImage: "questionmark.circle")
                .font(.headline)
                .foregroundStyle(.orange)

            // Condition picker
            VStack(spacing: 0) {
                ForEach(ConditionType.allCases) { type in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            conditionType = type
                            conditionParam = type.defaultParameter
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: type.icon)
                                .frame(width: 24)
                                .foregroundStyle(conditionType == type ? .orange : .secondary)
                            Text(type.displayName)
                                .font(.subheadline)
                                .foregroundStyle(conditionType == type ? .primary : .secondary)
                            Spacer()
                            if conditionType == type {
                                Image(systemName: "checkmark")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(conditionType == type ? Color.orange.opacity(0.1) : Color.clear)
                    }

                    if type != ConditionType.allCases.last {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 12))

            // Parameter control
            if conditionType.needsParameter {
                parameterControl(
                    label: conditionType.parameterLabel,
                    value: $conditionParam,
                    range: conditionType.parameterRange,
                    step: conditionType.parameterStep,
                    unit: conditionType.parameterUnit,
                    isInteger: conditionType.parameterStep >= 1
                )
            } else if let explanation = conditionType.explanation {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(.blue)
                    Text(explanation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(Color.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("THEN", systemImage: "bolt.circle")
                .font(.headline)
                .foregroundStyle(.blue)

            // 2x2 action grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(ActionType.allCases) { type in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            actionType = type
                            actionParam = type.defaultParameter
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: type.icon)
                                .font(.title2)
                                .foregroundStyle(actionType == type ? actionColor(for: type) : .secondary)
                            Text(type.displayName)
                                .font(.subheadline)
                                .fontWeight(actionType == type ? .semibold : .regular)
                                .foregroundStyle(actionType == type ? .primary : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(actionType == type ? actionColor(for: type).opacity(0.1) : Color(.secondarySystemGroupedBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(actionType == type ? actionColor(for: type) : Color.clear, lineWidth: 2)
                        )
                    }
                }
            }

            // Percent slider
            if actionType.needsParameter {
                parameterControl(
                    label: "Amount",
                    value: $actionParam,
                    range: actionType.parameterRange,
                    step: 10,
                    unit: "%",
                    isInteger: true
                )
            }
        }
    }

    // MARK: - Helpers

    private func formatParameter(value: Double, unit: String, isInteger: Bool) -> String {
        let numStr = isInteger ? "\(Int(value))" : String(format: "%.1f", value)
        if unit == "%" {
            return numStr + "%"
        } else {
            return unit + numStr
        }
    }

    private func actionColor(for type: ActionType) -> Color {
        switch type {
        case .buyAll, .buyPercent: .green
        case .sellAll, .sellPercent: .red
        }
    }

    private func parameterControl(
        label: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double,
        unit: String,
        isInteger: Bool
    ) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(formatParameter(value: value.wrappedValue, unit: unit, isInteger: isInteger))
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .monospacedDigit()
            }
            Slider(value: value, in: range, step: step)
                .tint(.blue)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
    }
}
