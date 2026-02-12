import SwiftUI

struct ResultsView: View {
    let result: GameResult
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Stars
                HStack(spacing: 8) {
                    ForEach(1...3, id: \.self) { star in
                        Image(systemName: star <= result.score.stars ? "star.fill" : "star")
                            .font(.system(size: 44))
                            .foregroundStyle(star <= result.score.stars ? .yellow : .gray.opacity(0.3))
                            .scaleEffect(star <= result.score.stars ? 1.0 : 0.8)
                    }
                }
                .padding(.top, 32)

                // Pass/Fail
                Text(result.score.passed ? "LEVEL PASSED" : "TRY AGAIN")
                    .font(.system(.title, design: .rounded, weight: .black))
                    .foregroundStyle(result.score.passed ? .green : .red)

                // Total Score
                Text("\(Int(result.score.totalScore))")
                    .font(.system(size: 72, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                Text("TOTAL SCORE")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // Score breakdown
                VStack(spacing: 12) {
                    scoreRow(title: "Return", score: result.score.returnScore, maxScore: 40, color: .green)
                    scoreRow(title: "Risk Management", score: result.score.riskScore, maxScore: 30, color: .blue)
                    scoreRow(title: "Consistency", score: result.score.consistencyScore, maxScore: 30, color: .purple)
                }
                .padding(.horizontal, 24)

                // Stats grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    StatCard(title: "Win Rate", value: result.winRatePercent, icon: "percent")
                    StatCard(title: "Median Return", value: result.medianReturnPercent, icon: "chart.line.uptrend.xyaxis")
                    StatCard(title: "Profitable", value: "\(result.profitableCount)/\(result.totalPaths)", icon: "checkmark.circle")
                    StatCard(
                        title: "Max Drawdown",
                        value: String(format: "%.1f%%", result.score.averageMaxDrawdown * 100),
                        icon: "arrow.down.right"
                    )
                }
                .padding(.horizontal, 24)

                // Actions
                VStack(spacing: 12) {
                    Button {
                        appState.popToRoot()
                    } label: {
                        Label("Back to Campaign", systemImage: "map")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Results")
    }

    private func scoreRow(title: String, score: Double, maxScore: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.subheadline)
                Spacer()
                Text("\(Int(score))/\(Int(maxScore))")
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.15))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * score / maxScore)
                }
            }
            .frame(height: 8)
        }
    }
}
