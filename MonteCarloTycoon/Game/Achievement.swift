import SwiftUI

enum AchievementId: String, CaseIterable, Codable, Sendable {
    // Core
    case firstWin
    case perfectScore
    case tycoon

    // Star collectors
    case starCollector10
    case starCollector30
    case starCollector60
    case starCollector90

    // Chapters
    case chapter1Complete
    case chapter2Complete
    case chapter3Complete
    case chapter4Complete
    case chapter5Complete
    case chapter6Complete
    case chapter7Complete
    case chapter8Complete
    case chapter9Complete
    case chapter10Complete

    // Streaks
    case streakMaster7
    case streakMaster30

    // Veterans
    case simVeteran50
    case simVeteran100

    // Scenario-based
    case riskManager
    case bearSurvivor
}

struct AchievementDefinition: Sendable {
    let id: AchievementId
    let title: String
    let description: String
    let icon: String
    let color: Color

    static let all: [AchievementDefinition] = [
        // Core
        AchievementDefinition(id: .firstWin, title: "First Win", description: "Complete your first level", icon: "flag.fill", color: .green),
        AchievementDefinition(id: .perfectScore, title: "Perfect Score", description: "Earn 3 stars on any level", icon: "star.circle.fill", color: .yellow),
        AchievementDefinition(id: .tycoon, title: "Tycoon", description: "Complete all 30 levels", icon: "building.columns.fill", color: .purple),

        // Star collectors
        AchievementDefinition(id: .starCollector10, title: "Star Collector", description: "Earn 10 stars total", icon: "star.fill", color: .yellow),
        AchievementDefinition(id: .starCollector30, title: "Star Hoarder", description: "Earn 30 stars total", icon: "star.fill", color: .orange),
        AchievementDefinition(id: .starCollector60, title: "Star Master", description: "Earn 60 stars total", icon: "star.fill", color: .red),
        AchievementDefinition(id: .starCollector90, title: "Constellation", description: "Earn 90 stars total", icon: "sparkles", color: .indigo),

        // Chapters
        AchievementDefinition(id: .chapter1Complete, title: "The Basics", description: "Complete Chapter 1", icon: "1.circle.fill", color: .blue),
        AchievementDefinition(id: .chapter2Complete, title: "Volatility Pro", description: "Complete Chapter 2", icon: "2.circle.fill", color: .blue),
        AchievementDefinition(id: .chapter3Complete, title: "Advanced Trader", description: "Complete Chapter 3", icon: "3.circle.fill", color: .blue),
        AchievementDefinition(id: .chapter4Complete, title: "Expert Mode", description: "Complete Chapter 4", icon: "4.circle.fill", color: .blue),
        AchievementDefinition(id: .chapter5Complete, title: "Risk Manager", description: "Complete Chapter 5", icon: "5.circle.fill", color: .teal),
        AchievementDefinition(id: .chapter6Complete, title: "Pattern Spotter", description: "Complete Chapter 6", icon: "6.circle.fill", color: .teal),
        AchievementDefinition(id: .chapter7Complete, title: "Market Veteran", description: "Complete Chapter 7", icon: "7.circle.fill", color: .mint),
        AchievementDefinition(id: .chapter8Complete, title: "Multi-Rule Master", description: "Complete Chapter 8", icon: "8.circle.fill", color: .mint),
        AchievementDefinition(id: .chapter9Complete, title: "Extreme Survivor", description: "Complete Chapter 9", icon: "9.circle.fill", color: .pink),
        AchievementDefinition(id: .chapter10Complete, title: "Champion", description: "Complete Chapter 10", icon: "10.circle.fill", color: .pink),

        // Streaks
        AchievementDefinition(id: .streakMaster7, title: "Week Warrior", description: "Maintain a 7-day streak", icon: "flame.fill", color: .orange),
        AchievementDefinition(id: .streakMaster30, title: "Monthly Master", description: "Maintain a 30-day streak", icon: "flame.circle.fill", color: .red),

        // Veterans
        AchievementDefinition(id: .simVeteran50, title: "Sim Veteran", description: "Run 50 simulations", icon: "chart.line.uptrend.xyaxis", color: .cyan),
        AchievementDefinition(id: .simVeteran100, title: "Sim Legend", description: "Run 100 simulations", icon: "chart.line.uptrend.xyaxis.circle.fill", color: .indigo),

        // Scenario-based
        AchievementDefinition(id: .riskManager, title: "Crisis Navigator", description: "Pass a crash scenario level", icon: "exclamationmark.triangle.fill", color: .red),
        AchievementDefinition(id: .bearSurvivor, title: "Bear Survivor", description: "Pass a bear market level", icon: "arrow.down.right.circle.fill", color: .brown),
    ]

    static func definition(for id: AchievementId) -> AchievementDefinition {
        all.first { $0.id == id }!
    }
}
