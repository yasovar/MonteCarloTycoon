import SwiftUI

struct LevelDetailView: View {
    let level: LevelDefinition
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 24) {
            // Level header
            VStack(spacing: 8) {
                Text("Level \(level.displayNumber)")
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
                Text(level.title)
                    .font(.title2)
                Text(level.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 32)

            // Scenario info
            VStack(spacing: 12) {
                infoRow(icon: "chart.xyaxis.line", label: "Market", value: level.scenario.name)
                infoRow(icon: "target", label: "Target Return", value: String(format: "%.0f%%", level.targetReturn * 100))
                infoRow(icon: "star", label: "Pass Score", value: "\(Int(level.passingScore))")
                infoRow(icon: "lightbulb", label: "Strategy", value: level.presetStrategy.name)
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 24)

            // Hint
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(.yellow)
                Text(level.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(Color.yellow.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 24)

            Spacer()

            Button {
                appState.navigate(to: .simulation(level))
            } label: {
                Label("START SIMULATION", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
        }
    }
}
