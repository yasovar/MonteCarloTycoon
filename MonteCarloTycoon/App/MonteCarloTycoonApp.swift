import SwiftUI
import StoreKit

@main
struct MonteCarloTycoonApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var campaignManager = CampaignManager()
    @StateObject private var subscriptionManager = SubscriptionManager()
    @StateObject private var achievementManager = AchievementManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(campaignManager)
                .environmentObject(subscriptionManager)
                .environmentObject(achievementManager)
                .task {
                    await subscriptionManager.checkEntitlements()
                    if subscriptionManager.isPremium {
                        appState.isPremium = true
                        appState.save()
                    }
                }
                .task {
                    // Listen for transaction updates (renewals, revocations)
                    for await result in Transaction.updates {
                        if case .verified(let transaction) = result {
                            await transaction.finish()
                            await subscriptionManager.checkEntitlements()
                            appState.isPremium = subscriptionManager.isPremium
                            appState.save()
                        }
                    }
                }
                .onAppear {
                    HapticsManager.shared.isEnabled = appState.hapticEnabled
                }
                .onChange(of: appState.hapticEnabled) { _, enabled in
                    HapticsManager.shared.isEnabled = enabled
                }
        }
    }
}
