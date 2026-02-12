import SwiftUI

@MainActor
final class CampaignManager: ObservableObject {
    @Published var levels: [LevelDefinition] = []
    @Published var completedLevels: [String: Int] = [:] // levelId: bestStars

    init() {
        loadLevels()
    }

    func loadLevels() {
        levels = Self.builtInLevels
    }

    func isUnlocked(_ level: LevelDefinition) -> Bool {
        // First level always unlocked
        if level.chapter == 1 && level.level == 1 { return true }

        // Find previous level
        guard let index = levels.firstIndex(where: { $0.id == level.id }),
              index > 0 else { return true }

        let previous = levels[index - 1]
        return completedLevels[previous.id] != nil
    }

    func bestStars(for levelId: String) -> Int {
        completedLevels[levelId] ?? 0
    }

    func recordCompletion(levelId: String, stars: Int) {
        let current = completedLevels[levelId] ?? 0
        if stars > current {
            completedLevels[levelId] = stars
        }
    }

    var totalStars: Int {
        completedLevels.values.reduce(0, +)
    }

    var completionPercent: Double {
        guard !levels.isEmpty else { return 0 }
        return Double(completedLevels.count) / Double(levels.count)
    }

    // MARK: - Built-in Levels

    static let builtInLevels: [LevelDefinition] = [
        // Chapter 1: Basics
        LevelDefinition(
            id: "1_1", chapter: 1, level: 1,
            title: "Your First Trade",
            subtitle: "Learn the basics of Buy & Hold",
            scenarioName: "gentleBull",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 30,
            isPremium: false,
            hint: "In a rising market, simply buying and holding works well."
        ),
        LevelDefinition(
            id: "1_2", chapter: 1, level: 2,
            title: "The Dip Buyer",
            subtitle: "Buy when prices fall",
            scenarioName: "gentleBull",
            strategyPresetName: "dipBuyer",
            targetReturn: 0.08,
            passingScore: 40,
            isPremium: false,
            hint: "Buying dips in a bull market can boost your returns."
        ),
        LevelDefinition(
            id: "1_3", chapter: 1, level: 3,
            title: "Take Profits",
            subtitle: "Lock in gains before they disappear",
            scenarioName: "gentleBull",
            strategyPresetName: "profitTaker",
            targetReturn: 0.10,
            passingScore: 45,
            isPremium: false,
            hint: "Taking profits reduces risk but may cap your upside."
        ),

        // Chapter 2: Volatility
        LevelDefinition(
            id: "2_1", chapter: 2, level: 1,
            title: "Wild Ride",
            subtitle: "Survive a volatile market",
            scenarioName: "volatile",
            strategyPresetName: "cautious",
            targetReturn: 0.05,
            passingScore: 40,
            isPremium: false,
            hint: "In volatile markets, being cautious and buying gradually helps."
        ),
        LevelDefinition(
            id: "2_2", chapter: 2, level: 2,
            title: "Calm Waters",
            subtitle: "Extract value from a quiet market",
            scenarioName: "calmWaters",
            strategyPresetName: "movingAverageTrader",
            targetReturn: 0.03,
            passingScore: 50,
            isPremium: false,
            hint: "Moving average crossovers help find entry points in calm markets."
        ),
    ]
}
