import SwiftUI

enum AppScreen: Hashable {
    case home
    case campaign
    case levelBriefing(LevelDefinition)
    case strategyWorkshop(LevelDefinition)
    case simulation(LevelDefinition, StrategyDefinition)
    case results(GameResult)
    case paywall
    case onboarding
    case settings
    case achievements
}

@MainActor
final class AppState: ObservableObject {
    @Published var navigationPath = NavigationPath()
    @Published var isPremium: Bool = false
    @Published var dailySimsUsed: Int = 0
    @Published var hasCompletedOnboarding: Bool = false
    @Published var lastPlayedDate: String = ""
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var totalSimulations: Int = 0
    @Published var soundEnabled: Bool = true
    @Published var hapticEnabled: Bool = true
    @Published var notificationsEnabled: Bool = false

    let dailyFreeSimLimit = 3

    private static let defaults = UserDefaults.standard

    init() {
        let d = Self.defaults
        self.isPremium = d.bool(forKey: "isPremium")
        self.dailySimsUsed = d.integer(forKey: "dailySimsUsed")
        self.hasCompletedOnboarding = d.bool(forKey: "hasCompletedOnboarding")
        self.lastPlayedDate = d.string(forKey: "lastPlayedDate") ?? ""
        self.currentStreak = d.integer(forKey: "currentStreak")
        self.longestStreak = d.integer(forKey: "longestStreak")
        self.totalSimulations = d.integer(forKey: "totalSimulations")
        self.soundEnabled = d.object(forKey: "soundEnabled") == nil ? true : d.bool(forKey: "soundEnabled")
        self.hapticEnabled = d.object(forKey: "hapticEnabled") == nil ? true : d.bool(forKey: "hapticEnabled")
        self.notificationsEnabled = d.bool(forKey: "notificationsEnabled")

        checkDailyReset()
    }

    var canSimulate: Bool {
        isPremium || dailySimsUsed < dailyFreeSimLimit
    }

    func navigate(to screen: AppScreen) {
        navigationPath.append(screen)
    }

    func popToRoot() {
        navigationPath = NavigationPath()
    }

    func recordSimulation() {
        checkDailyReset()
        dailySimsUsed += 1
        totalSimulations += 1
        lastPlayedDate = Self.todayString()
        save()
    }

    func updateStreak() {
        let today = Self.todayString()

        if lastPlayedDate == today {
            // Already updated today
            return
        }

        let yesterday = Self.yesterdayString()
        if lastPlayedDate == yesterday {
            currentStreak += 1
        } else {
            currentStreak = 1
        }

        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }

        lastPlayedDate = today
        save()
    }

    func save() {
        let d = Self.defaults
        d.set(isPremium, forKey: "isPremium")
        d.set(dailySimsUsed, forKey: "dailySimsUsed")
        d.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        d.set(lastPlayedDate, forKey: "lastPlayedDate")
        d.set(currentStreak, forKey: "currentStreak")
        d.set(longestStreak, forKey: "longestStreak")
        d.set(totalSimulations, forKey: "totalSimulations")
        d.set(soundEnabled, forKey: "soundEnabled")
        d.set(hapticEnabled, forKey: "hapticEnabled")
        d.set(notificationsEnabled, forKey: "notificationsEnabled")
    }

    func resetProgress() {
        dailySimsUsed = 0
        currentStreak = 0
        longestStreak = 0
        totalSimulations = 0
        lastPlayedDate = ""
        save()
    }

    // MARK: - Daily Reset

    private func checkDailyReset() {
        let today = Self.todayString()
        if !lastPlayedDate.isEmpty && lastPlayedDate != today {
            dailySimsUsed = 0
        }
    }

    // MARK: - Date Helpers

    static func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    static func yesterdayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        return formatter.string(from: yesterday)
    }
}
