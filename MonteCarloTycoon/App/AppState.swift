import SwiftUI

enum AppScreen: Hashable {
    case home
    case campaign
    case levelDetail(LevelDefinition)
    case simulation(LevelDefinition)
    case results(GameResult)
    case strategyBuilder
    case paywall
    case onboarding
}

@MainActor
final class AppState: ObservableObject {
    @Published var navigationPath = NavigationPath()
    @Published var isPremium = false
    @Published var dailySimsUsed = 0
    @Published var hasCompletedOnboarding = false

    let dailyFreeSimLimit = 3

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
        dailySimsUsed += 1
    }
}
