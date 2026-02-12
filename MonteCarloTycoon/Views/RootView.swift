import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack(path: $appState.navigationPath) {
            HomeView()
                .navigationDestination(for: AppScreen.self) { screen in
                    switch screen {
                    case .home:
                        HomeView()
                    case .campaign:
                        CampaignMapView()
                    case .levelDetail(let level):
                        LevelDetailView(level: level)
                    case .simulation(let level):
                        SimulationView(level: level)
                    case .results(let result):
                        ResultsView(result: result)
                    case .strategyBuilder:
                        Text("Strategy Builder — Coming Soon")
                    case .paywall:
                        PaywallView()
                    case .onboarding:
                        OnboardingView()
                    }
                }
        }
    }
}
