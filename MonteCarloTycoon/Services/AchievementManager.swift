import SwiftUI

@MainActor
final class AchievementManager: ObservableObject {
    @Published var unlockedAchievements: Set<AchievementId> = []
    @Published var newlyUnlocked: AchievementId?

    private static let storageKey = "unlockedAchievements"

    init() {
        load()
    }

    var unlockedCount: Int { unlockedAchievements.count }
    var totalCount: Int { AchievementId.allCases.count }

    @discardableResult
    func unlock(_ id: AchievementId) -> Bool {
        guard !unlockedAchievements.contains(id) else { return false }
        unlockedAchievements.insert(id)
        save()
        HapticsManager.shared.success()

        newlyUnlocked = id
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            if newlyUnlocked == id {
                withAnimation { newlyUnlocked = nil }
            }
        }
        return true
    }

    func evaluate(appState: AppState, campaignManager: CampaignManager) {
        let completed = campaignManager.completedLevels
        let levels = campaignManager.levels
        let totalStars = campaignManager.totalStars

        // First Win
        if !completed.isEmpty {
            unlock(.firstWin)
        }

        // Perfect Score
        if completed.values.contains(where: { $0 >= 3 }) {
            unlock(.perfectScore)
        }

        // Tycoon
        if completed.count >= levels.count {
            unlock(.tycoon)
        }

        // Star collectors
        if totalStars >= 10 { unlock(.starCollector10) }
        if totalStars >= 30 { unlock(.starCollector30) }
        if totalStars >= 60 { unlock(.starCollector60) }
        if totalStars >= 90 { unlock(.starCollector90) }

        // Chapter completion
        let chapterAchievements: [Int: AchievementId] = [
            1: .chapter1Complete, 2: .chapter2Complete, 3: .chapter3Complete,
            4: .chapter4Complete, 5: .chapter5Complete, 6: .chapter6Complete,
            7: .chapter7Complete, 8: .chapter8Complete, 9: .chapter9Complete,
            10: .chapter10Complete
        ]
        for (chapter, achievementId) in chapterAchievements {
            let chapterLevels = levels.filter { $0.chapter == chapter }
            if !chapterLevels.isEmpty && chapterLevels.allSatisfy({ completed[$0.id] != nil }) {
                unlock(achievementId)
            }
        }

        // Streaks
        if appState.longestStreak >= 7 { unlock(.streakMaster7) }
        if appState.longestStreak >= 30 { unlock(.streakMaster30) }

        // Sim veterans
        if appState.totalSimulations >= 50 { unlock(.simVeteran50) }
        if appState.totalSimulations >= 100 { unlock(.simVeteran100) }

        // Scenario-based: check if any completed level uses crash/bear scenarios
        let crashScenarios = ["crashRecovery", "flashCrash", "blackSwan"]
        let bearScenarios = ["bearMarket"]

        for level in levels where completed[level.id] != nil {
            if crashScenarios.contains(level.scenarioName) {
                unlock(.riskManager)
            }
            if bearScenarios.contains(level.scenarioName) {
                unlock(.bearSurvivor)
            }
        }
    }

    func reset() {
        unlockedAchievements.removeAll()
        newlyUnlocked = nil
        save()
    }

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(Array(unlockedAchievements)) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let decoded = try? JSONDecoder().decode([AchievementId].self, from: data) else { return }
        unlockedAchievements = Set(decoded)
    }
}
