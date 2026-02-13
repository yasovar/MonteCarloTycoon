import SwiftUI

struct CampaignMapView: View {
    @EnvironmentObject private var campaignManager: CampaignManager
    @EnvironmentObject private var appState: AppState

    private var chapters: [Int: [LevelDefinition]] {
        Dictionary(grouping: campaignManager.levels, by: \.chapter)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Progress header
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                        Text("\(campaignManager.totalStars)/\(campaignManager.levels.count * 3)")
                            .font(.system(.title2, design: .rounded, weight: .bold))
                        Text("Stars")
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: campaignManager.completionPercent)
                        .tint(.yellow)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                // Chapters
                ForEach(chapters.keys.sorted(), id: \.self) { chapter in
                    if let levels = chapters[chapter] {
                        chapterSection(chapter: chapter, levels: levels)
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Campaign")
    }

    private func chapterTitle(for chapter: Int) -> String {
        switch chapter {
        case 1: "The Basics"
        case 2: "Volatility"
        case 3: "Advanced"
        case 4: "Expert"
        case 5: "Risk Management"
        case 6: "Pattern Recognition"
        case 7: "Advanced Markets"
        case 8: "Multi-Rule Mastery"
        case 9: "Extreme Conditions"
        case 10: "Championship"
        default: ""
        }
    }

    private func chapterSection(chapter: Int, levels: [LevelDefinition]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Chapter \(chapter)")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                let subtitle = chapterTitle(for: chapter)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)

            ForEach(levels) { level in
                levelRow(level: level)
            }
        }
    }

    private func levelRow(level: LevelDefinition) -> some View {
        let unlocked = campaignManager.isUnlocked(level)
        let stars = campaignManager.bestStars(for: level.id)

        return Button {
            if unlocked {
                if level.isPremium && !appState.isPremium {
                    appState.navigate(to: .paywall)
                } else {
                    appState.navigate(to: .levelBriefing(level))
                }
            }
        } label: {
            HStack(spacing: 16) {
                // Level number
                ZStack {
                    Circle()
                        .fill(unlocked ? Color.blue : Color(.systemGray4))
                        .frame(width: 48, height: 48)
                    if !unlocked {
                        Circle()
                            .strokeBorder(Color(.systemGray2), lineWidth: 1.5)
                            .frame(width: 48, height: 48)
                    }
                    Text(level.displayNumber)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .foregroundStyle(unlocked ? .white : Color(.systemGray))
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(level.title)
                            .font(.headline)
                            .foregroundStyle(unlocked ? .primary : .secondary)
                        if level.isPremium {
                            Image(systemName: "crown.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                        }
                    }
                    Text(level.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Stars / status + best score
                if stars > 0 {
                    VStack(alignment: .trailing, spacing: 2) {
                        HStack(spacing: 2) {
                            ForEach(1...3, id: \.self) { s in
                                Image(systemName: s <= stars ? "star.fill" : "star")
                                    .font(.caption)
                                    .foregroundStyle(s <= stars ? .yellow : .gray.opacity(0.3))
                            }
                        }
                        if let best = campaignManager.bestScores[level.id] {
                            Text("\(Int(best))/100")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                } else if campaignManager.completedLevels[level.id] != nil {
                    VStack(alignment: .trailing, spacing: 2) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                        if let best = campaignManager.bestScores[level.id] {
                            Text("\(Int(best))/100")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                } else if !unlocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 16)
        }
        .disabled(!unlocked)
    }
}
