import SwiftUI

@MainActor
final class CampaignManager: ObservableObject {
    @Published var levels: [LevelDefinition] = []
    @Published var completedLevels: [String: Int] = [:] // levelId: bestStars
    @Published var bestScores: [String: Double] = [:] // levelId: bestTotalScore

    init() {
        // Restore persisted progress
        if let data = UserDefaults.standard.data(forKey: "completedLevels"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            self.completedLevels = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "bestScores"),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: data) {
            self.bestScores = decoded
        }
        loadLevels()
    }

    func save() {
        if let data = try? JSONEncoder().encode(completedLevels) {
            UserDefaults.standard.set(data, forKey: "completedLevels")
        }
        if let data = try? JSONEncoder().encode(bestScores) {
            UserDefaults.standard.set(data, forKey: "bestScores")
        }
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

    func recordCompletion(levelId: String, stars: Int, passed: Bool, score: Double = 0) {
        let current = completedLevels[levelId]
        if passed && current == nil {
            // First time passing — record even if 0 stars
            completedLevels[levelId] = stars
        } else if let current, stars > current {
            // Upgrade stars
            completedLevels[levelId] = stars
        }
        // Track best score
        let currentBest = bestScores[levelId] ?? 0
        if score > currentBest {
            bestScores[levelId] = score
        }
        save()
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
        // Chapter 1: The Basics (tutorials)
        LevelDefinition(
            id: "1_1", chapter: 1, level: 1,
            title: "Your First Trade",
            subtitle: "Learn the basics of Buy & Hold",
            scenarioName: "gentleBull",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 30,
            isPremium: false,
            hint: "In a rising market, simply buying and holding works well.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "1_2", chapter: 1, level: 2,
            title: "The Dip Buyer",
            subtitle: "Buy when prices fall",
            scenarioName: "volatile",
            strategyPresetName: "dipBuyer",
            targetReturn: 0.03,
            passingScore: 25,
            isPremium: false,
            hint: "In a volatile market, dips happen often — that's when this strategy shines.",
            isTutorial: true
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
            hint: "Taking profits reduces risk but may cap your upside.",
            isTutorial: true
        ),

        // Chapter 2: Volatility (tutorials)
        LevelDefinition(
            id: "2_1", chapter: 2, level: 1,
            title: "Wild Ride",
            subtitle: "Survive a volatile market",
            scenarioName: "volatile",
            strategyPresetName: "cautious",
            targetReturn: 0.05,
            passingScore: 40,
            isPremium: false,
            hint: "In volatile markets, being cautious and buying gradually helps.",
            isTutorial: true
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
            hint: "Moving average crossovers help find entry points in calm markets.",
            isTutorial: true
        ),

        // Chapter 3: Advanced (non-tutorial, free)
        LevelDefinition(
            id: "3_1", chapter: 3, level: 1,
            title: "Crash & Recovery",
            subtitle: "Navigate a market crash and bounce back",
            scenarioName: "crashRecovery",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 40,
            isPremium: false,
            hint: "After a crash, the market often recovers. Patience can pay off.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "3_2", chapter: 3, level: 2,
            title: "Sideways Grind",
            subtitle: "Find opportunity in a flat market",
            scenarioName: "sideways",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.03,
            passingScore: 45,
            isPremium: false,
            hint: "In a sideways market, buying dips and taking profits on rallies can help.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "3_3", chapter: 3, level: 3,
            title: "Bear Survival",
            subtitle: "Limit your losses in a falling market",
            scenarioName: "bearMarket",
            strategyPresetName: "buyAndHold",
            targetReturn: -0.05,
            passingScore: 35,
            isPremium: false,
            hint: "In a bear market, the goal is survival. Losing less than the market is winning.",
            isTutorial: false
        ),

        // Chapter 4: Expert (non-tutorial, free for now)
        LevelDefinition(
            id: "4_1", chapter: 4, level: 1,
            title: "Double Dip",
            subtitle: "Survive two crashes in one year",
            scenarioName: "doubleDip",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 45,
            isPremium: false,
            hint: "Two crashes test your nerves. A strategy that buys gradually can help.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "4_2", chapter: 4, level: 2,
            title: "Bubble Burst",
            subtitle: "Ride the bubble, survive the pop",
            scenarioName: "bubbleBurst",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.10,
            passingScore: 50,
            isPremium: false,
            hint: "The market rockets up then crashes hard. Taking profits before the burst is key.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "4_3", chapter: 4, level: 3,
            title: "Free Play",
            subtitle: "Build your ultimate strategy",
            scenarioName: "gentleBull",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.15,
            passingScore: 55,
            isPremium: false,
            hint: "Combine everything you've learned. Use multiple rules for the best results.",
            isTutorial: false
        ),

        // ── Chapter 5: Risk Management ──
        // Introduces trailing stops and portfolio protection

        LevelDefinition(
            id: "5_1", chapter: 5, level: 1,
            title: "The Safety Net",
            subtitle: "Learn to use a trailing stop",
            scenarioName: "volatile",
            strategyPresetName: "trailingStopTrader",
            targetReturn: 0.05,
            passingScore: 40,
            isPremium: false,
            hint: "A trailing stop sells when the price drops a % from its peak — it locks in gains automatically.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "5_2", chapter: 5, level: 2,
            title: "Capital Shield",
            subtitle: "Protect your portfolio from big drops",
            scenarioName: "crashRecovery",
            strategyPresetName: "portfolioProtector",
            targetReturn: 0.03,
            passingScore: 35,
            isPremium: false,
            hint: "When your portfolio drops too much, cutting losses early saves capital for recovery.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "5_3", chapter: 5, level: 3,
            title: "Bear Defense",
            subtitle: "Use risk tools to survive a bear market",
            scenarioName: "bearMarket",
            strategyPresetName: "buyAndHold",
            targetReturn: -0.08,
            passingScore: 35,
            isPremium: false,
            hint: "Try combining a trailing stop with dip buying. Exit early, re-enter when prices are cheap.",
            isTutorial: false
        ),

        // ── Chapter 6: Pattern Recognition ──
        // Introduces consecutive days and volatility spike

        LevelDefinition(
            id: "6_1", chapter: 6, level: 1,
            title: "Momentum Shift",
            subtitle: "Spot when momentum changes direction",
            scenarioName: "sideways",
            strategyPresetName: "momentumRider",
            targetReturn: 0.02,
            passingScore: 40,
            isPremium: false,
            hint: "When prices fall for several days straight, momentum has shifted. React before it's too late.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "6_2", chapter: 6, level: 2,
            title: "Storm Warning",
            subtitle: "Detect and dodge volatility spikes",
            scenarioName: "volatile",
            strategyPresetName: "volatilityDodger",
            targetReturn: 0.05,
            passingScore: 40,
            isPremium: false,
            hint: "When daily price swings suddenly double, it's a sign of instability. Reduce your exposure.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "6_3", chapter: 6, level: 3,
            title: "Reading the Signs",
            subtitle: "Combine pattern indicators for better timing",
            scenarioName: "doubleDip",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 45,
            isPremium: false,
            hint: "Use consecutive drop days AND moving averages together for higher confidence signals.",
            isTutorial: false
        ),

        // ── Chapter 7: Advanced Markets ──
        // Harder scenarios, no more tutorials

        LevelDefinition(
            id: "7_1", chapter: 7, level: 1,
            title: "Flash Crash",
            subtitle: "A sudden one-day market crash",
            scenarioName: "flashCrash",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 45,
            isPremium: false,
            hint: "Flash crashes recover fast. Don't panic-sell at the bottom.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "7_2", chapter: 7, level: 2,
            title: "Melt Up",
            subtitle: "Ride an accelerating rally",
            scenarioName: "meltUp",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.25,
            passingScore: 50,
            isPremium: false,
            hint: "Everything is going up fast. A trailing stop captures the upside while protecting the downside.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "7_3", chapter: 7, level: 3,
            title: "Whipsaw",
            subtitle: "Survive violent moves in both directions",
            scenarioName: "whipsaw",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.0,
            passingScore: 40,
            isPremium: false,
            hint: "The market fakes you out constantly. Smaller positions and patience help here.",
            isTutorial: false
        ),

        // ── Chapter 8: Multi-Rule Mastery ──
        // Scenarios that require 3+ rules to beat

        LevelDefinition(
            id: "8_1", chapter: 8, level: 1,
            title: "Slow Bleed",
            subtitle: "Stop the quiet decline from draining you",
            scenarioName: "slowBleed",
            strategyPresetName: "buyAndHold",
            targetReturn: -0.10,
            passingScore: 40,
            isPremium: false,
            hint: "This market falls slowly. A trailing stop or portfolio drop limit catches the decline early.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "8_2", chapter: 8, level: 2,
            title: "Roller Coaster",
            subtitle: "Multiple big swings — keep your head",
            scenarioName: "rollerCoaster",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.08,
            passingScore: 50,
            isPremium: false,
            hint: "You need rules for buying dips AND selling rallies. One direction won't cut it.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "8_3", chapter: 8, level: 3,
            title: "Bubble Rider",
            subtitle: "Ride the bubble up, escape before the pop",
            scenarioName: "bubbleBurst",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.15,
            passingScore: 55,
            isPremium: false,
            hint: "Combine a trailing stop with profit-taking. Capture the rally, exit before the crash.",
            isTutorial: false
        ),

        // ── Chapter 9: Extreme Conditions ──
        // The toughest markets — no hints about which conditions to use

        LevelDefinition(
            id: "9_1", chapter: 9, level: 1,
            title: "Black Swan",
            subtitle: "An unprecedented crash nobody saw coming",
            scenarioName: "blackSwan",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.0,
            passingScore: 45,
            isPremium: false,
            hint: "Hope is not a strategy. Have a plan for when the unthinkable happens.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "9_2", chapter: 9, level: 2,
            title: "The Long Game",
            subtitle: "Two years of market action",
            scenarioName: "longBull",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.20,
            passingScore: 50,
            isPremium: false,
            hint: "More time means more opportunity — and more things that can go wrong.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "9_3", chapter: 9, level: 3,
            title: "Triple Threat",
            subtitle: "Bear market meets volatility meets shocks",
            scenarioName: "whipsaw",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.03,
            passingScore: 55,
            isPremium: false,
            hint: "Everything you've learned comes together here. Multi-rule strategies are essential.",
            isTutorial: false
        ),

        // ── Chapter 10: Championship ──
        // Ultimate tests — minimal hints, maximum difficulty

        LevelDefinition(
            id: "10_1", chapter: 10, level: 1,
            title: "Grand Master",
            subtitle: "Can you profit in any market?",
            scenarioName: "rollerCoaster",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.15,
            passingScore: 60,
            isPremium: false,
            hint: "You're on your own now.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "10_2", chapter: 10, level: 2,
            title: "Wall Street Legend",
            subtitle: "The ultimate challenge",
            scenarioName: "blackSwan",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.10,
            passingScore: 65,
            isPremium: false,
            hint: "Legends don't follow — they lead.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "10_3", chapter: 10, level: 3,
            title: "Perfect Storm",
            subtitle: "Every market nightmare at once",
            scenarioName: "rollerCoaster",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.20,
            passingScore: 65,
            isPremium: false,
            hint: "There is no hint. Build your masterpiece.",
            isTutorial: false
        ),
        LevelDefinition(
            id: "10_4", chapter: 10, level: 4,
            title: "Immortal",
            subtitle: "Profit through the impossible",
            scenarioName: "whipsaw",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.10,
            passingScore: 70,
            isPremium: false,
            hint: "Only the best of the best reach this level.",
            isTutorial: false
        ),

        // ── Chapter 11: Regime-Switching & Jump-Diffusion ──
        // Markets that change character mid-year and have random crash events

        LevelDefinition(
            id: "11_1", chapter: 11, level: 1,
            title: "Two Faces",
            subtitle: "The market flips from bull to bear mid-year",
            scenarioName: "regimeShift",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.03,
            passingScore: 40,
            isPremium: true,
            hint: "The first half is easy — the second half punishes complacency. Adapt your strategy for when conditions change.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "11_2", chapter: 11, level: 2,
            title: "Random Shocks",
            subtitle: "Unpredictable crash events hit at random",
            scenarioName: "jumpZone",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.05,
            passingScore: 40,
            isPremium: true,
            hint: "Unlike fixed shocks, these crashes are random — every simulation is different. Risk management is essential.",
            isTutorial: true
        ),
        LevelDefinition(
            id: "11_3", chapter: 11, level: 3,
            title: "Perfect Storm",
            subtitle: "Regime changes AND random shocks — survive the chaos",
            scenarioName: "perfectStorm",
            strategyPresetName: "buyAndHold",
            targetReturn: 0.0,
            passingScore: 45,
            isPremium: true,
            hint: "Everything changes, and crashes can strike at any moment. Only a multi-rule strategy can weather this.",
            isTutorial: false
        ),
    ]
}
