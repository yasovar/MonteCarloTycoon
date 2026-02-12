import SwiftData
import Foundation

@Model
final class PlayerProgress {
    var totalSimulations: Int
    var completedLevelIds: [String]
    var levelStars: [String: Int] // levelId: bestStars
    var currentStreak: Int
    var lastPlayedDate: Date?
    var isPremium: Bool

    init() {
        self.totalSimulations = 0
        self.completedLevelIds = []
        self.levelStars = [:]
        self.currentStreak = 0
        self.lastPlayedDate = nil
        self.isPremium = false
    }

    func recordCompletion(levelId: String, stars: Int) {
        if !completedLevelIds.contains(levelId) {
            completedLevelIds.append(levelId)
        }
        let current = levelStars[levelId] ?? 0
        if stars > current {
            levelStars[levelId] = stars
        }
        totalSimulations += 1
        lastPlayedDate = Date()
    }

    var totalStars: Int {
        levelStars.values.reduce(0, +)
    }
}
