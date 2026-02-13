import SwiftUI

struct ResultsView: View {
    let result: GameResult
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var campaignManager: CampaignManager

    @State private var revealedStars = 0
    @State private var displayedScore: Double = 0
    @State private var showContent = false

    private var nextLevel: LevelDefinition? {
        guard result.score.passed,
              let currentIndex = campaignManager.levels.firstIndex(where: { $0.id == result.levelId }),
              currentIndex + 1 < campaignManager.levels.count else { return nil }
        return campaignManager.levels[currentIndex + 1]
    }

    private var improvementHint: String? {
        guard result.score.passed, result.score.stars < 3 else { return nil }
        let scores = [
            ("Return", result.score.returnScore, 40.0),
            ("Risk Management", result.score.riskScore, 30.0),
            ("Consistency", result.score.consistencyScore, 30.0)
        ]
        // Find the weakest category by gap to max
        if let weakest = scores.max(by: { ($0.2 - $0.1) < ($1.2 - $1.1) }) {
            let needed = result.score.stars == 0 ? 40 : (result.score.stars == 1 ? 65 : 85)
            let nextStars = result.score.stars + 1
            return "Improve \(weakest.0) to reach \(needed)+ for \(nextStars) star\(nextStars == 1 ? "" : "s")"
        }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Stars or checkmark
                starsSection
                    .padding(.top, 32)

                // Pass/Fail
                Text(result.score.passed ? "LEVEL PASSED" : "TRY AGAIN")
                    .font(.system(.title, design: .rounded, weight: .black))
                    .foregroundStyle(result.score.passed ? .green : .red)
                    .opacity(showContent ? 1 : 0)

                // Streak indicator
                if result.score.passed && appState.currentStreak > 1 && showContent {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(.orange)
                        Text("\(appState.currentStreak) day streak!")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.1), in: Capsule())
                    .transition(.opacity.combined(with: .scale))
                }

                // Total Score (animated count-up)
                Text("\(Int(displayedScore))")
                    .font(.system(size: 72, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
                // Score context — previous best or "out of 100"
                if let previousBest = campaignManager.bestScores[result.levelId], showContent {
                    if result.score.totalScore > previousBest {
                        Text("NEW BEST! (was \(Int(previousBest)))")
                            .font(.system(.caption, design: .rounded, weight: .bold))
                            .foregroundStyle(.yellow)
                    } else {
                        Text("SCORE (best: \(Int(previousBest)))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("SCORE OUT OF 100")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // Improvement hint
                if let hint = improvementHint, showContent {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundStyle(.yellow)
                        Text(hint)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.yellow.opacity(0.1), in: Capsule())
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                // Score breakdown — real metrics
                if showContent {
                    VStack(spacing: 14) {
                        metricRow(
                            title: "Median Return",
                            metric: String(format: "%+.1f%%", result.score.medianReturn * 100),
                            detail: "target: \(String(format: "%.0f%%", result.level.targetReturn * 100))",
                            score: result.score.returnScore,
                            maxScore: 40,
                            color: .green
                        )
                        metricRow(
                            title: "Biggest Drop",
                            metric: String(format: "%.1f%%", result.score.averageMaxDrawdown * 100),
                            detail: "average worst drop from peak",
                            score: result.score.riskScore,
                            maxScore: 30,
                            color: .blue
                        )
                        metricRow(
                            title: "Win Rate",
                            metric: String(format: "%.0f%%", result.score.winRate * 100),
                            detail: "\(result.profitableCount)/\(result.totalPaths) paths profitable",
                            score: result.score.consistencyScore,
                            maxScore: 30,
                            color: .purple
                        )
                    }
                    .padding(.horizontal, 24)
                    .transition(.opacity)

                    // Actions — Next Level first for tutorials
                    actionButtons
                        .transition(.opacity)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Results")
        .onAppear {
            animateResults()
        }
    }

    // MARK: - Stars Section

    @ViewBuilder
    private var starsSection: some View {
        if result.score.stars == 0 && result.score.passed {
            // Passed with 0 stars — show checkmark instead of empty stars
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(.green)
                .scaleEffect(showContent ? 1.0 : 0.3)
                .opacity(showContent ? 1 : 0)
        } else {
            HStack(spacing: 8) {
                ForEach(1...3, id: \.self) { star in
                    Image(systemName: star <= revealedStars ? "star.fill" : "star")
                        .font(.system(size: 44))
                        .foregroundStyle(star <= revealedStars ? .yellow : .gray.opacity(0.3))
                        .scaleEffect(star <= revealedStars ? 1.0 : 0.8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.5), value: revealedStars)
                }
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            // For tutorials: Next Level is primary, Run Again is secondary
            // For non-tutorials: Try Different Strategy is primary
            if result.level.isTutorial {
                if let next = nextLevel {
                    nextLevelButton(next)
                }

                Button {
                    appState.navigationPath.removeLast(2)
                } label: {
                    Label("Run Again", systemImage: "arrow.clockwise")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            } else {
                Button {
                    appState.navigationPath.removeLast(2)
                } label: {
                    Label("Try Different Strategy", systemImage: "arrow.counterclockwise")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                if let next = nextLevel {
                    nextLevelButton(next)
                }
            }

            Button {
                appState.popToRoot()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    appState.navigate(to: .campaign)
                }
            } label: {
                Label("Back to Campaign", systemImage: "map")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 32)
    }

    private func nextLevelButton(_ next: LevelDefinition) -> some View {
        Button {
            appState.popToRoot()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                appState.navigate(to: .campaign)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    appState.navigate(to: .levelBriefing(next))
                }
            }
        } label: {
            Label("Next Level: \(next.title)", systemImage: "arrow.right.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(.blue)
    }

    // MARK: - Animation

    private func animateResults() {
        // Step 1: Count up score (0.8s) with tick haptics
        withAnimation(.easeOut(duration: 0.8)) {
            displayedScore = result.score.totalScore
        }
        for tick in 1...4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(tick) * 0.2) {
                HapticsManager.shared.lightImpact()
            }
        }

        // Step 2: Reveal stars one by one
        let stars = result.score.stars
        for i in 1...max(stars, 1) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3 + Double(i) * 0.3) {
                if i <= stars {
                    withAnimation {
                        revealedStars = i
                    }
                    HapticsManager.shared.mediumImpact()
                    HapticsManager.shared.playTick()
                }
            }
        }

        // Step 3: Show remaining content
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3 + Double(max(stars, 1)) * 0.3 + 0.2) {
            withAnimation(.easeOut(duration: 0.4)) {
                showContent = true
            }
            if result.score.passed {
                HapticsManager.shared.success()
                HapticsManager.shared.playDing()
            }
        }
    }

    // MARK: - Metric Row

    private func metricRow(title: String, metric: String, detail: String, score: Double, maxScore: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(metric)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(color)
            }
            Text(detail)
                .font(.caption2)
                .foregroundStyle(.tertiary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.15))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * min(score / maxScore, 1.0))
                }
            }
            .frame(height: 6)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}
