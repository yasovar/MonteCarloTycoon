import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var achievementManager: AchievementManager
    @State private var showOnboarding = false
    @State private var showPaywall = false
    @State private var showNotificationPrompt = false

    var body: some View {
        NavigationStack(path: $appState.navigationPath) {
            HomeView()
                .navigationDestination(for: AppScreen.self) { screen in
                    switch screen {
                    case .home:
                        HomeView()
                    case .campaign:
                        CampaignMapView()
                    case .levelBriefing(let level):
                        LevelBriefingView(level: level)
                    case .strategyWorkshop(let level):
                        StrategyWorkshopView(level: level)
                    case .simulation(let level, let strategy):
                        SimulationView(level: level, strategy: strategy)
                    case .results(let result):
                        ResultsView(result: result)
                    case .paywall:
                        PaywallView()
                    case .onboarding:
                        OnboardingView()
                    case .settings:
                        SettingsView()
                    case .achievements:
                        AchievementsView()
                    }
                }
        }
        // Achievement toast overlay
        .overlay(alignment: .top) {
            if let achievementId = achievementManager.newlyUnlocked {
                AchievementToast(achievementId: achievementId)
                    .padding(.top, 60)
                    .animation(.spring(duration: 0.5), value: achievementManager.newlyUnlocked)
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(onComplete: {
                showOnboarding = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showPaywall = true
                }
            })
            .environmentObject(appState)
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView()
                .environmentObject(appState)
        }
        .sheet(isPresented: $showNotificationPrompt) {
            NotificationPermissionSheet()
                .environmentObject(appState)
        }
        .onAppear {
            if !appState.hasCompletedOnboarding {
                showOnboarding = true
            }
        }
        .onChange(of: appState.totalSimulations) { _, newCount in
            // Trigger notification prompt after 3rd simulation (meaningful engagement)
            if newCount == 3 && !appState.notificationsEnabled {
                showNotificationPrompt = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            if appState.notificationsEnabled {
                NotificationManager.shared.reschedule(appState: appState)
            }
        }
    }
}
