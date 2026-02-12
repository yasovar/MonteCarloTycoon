import SwiftUI
import SwiftData

@main
struct MonteCarloTycoonApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var campaignManager = CampaignManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(campaignManager)
        }
        .modelContainer(for: PlayerProgress.self)
    }
}
