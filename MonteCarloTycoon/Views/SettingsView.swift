import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var campaignManager: CampaignManager
    @EnvironmentObject private var subscriptionManager: SubscriptionManager
    @EnvironmentObject private var achievementManager: AchievementManager
    @Environment(\.requestReview) private var requestReview

    @State private var showResetAlert = false
    @State private var isRestoring = false

    var body: some View {
        List {
            // Experience
            Section("Experience") {
                Toggle(isOn: $appState.soundEnabled) {
                    Label("Sound Effects", systemImage: "speaker.wave.2.fill")
                }
                .onChange(of: appState.soundEnabled) { _, _ in appState.save() }

                Toggle(isOn: $appState.hapticEnabled) {
                    Label("Haptic Feedback", systemImage: "hand.tap.fill")
                }
                .onChange(of: appState.hapticEnabled) { _, _ in appState.save() }
            }

            // Notifications
            Section {
                Toggle(isOn: $appState.notificationsEnabled) {
                    Label("Notifications", systemImage: "bell.fill")
                }
                .onChange(of: appState.notificationsEnabled) { _, enabled in
                    appState.save()
                    if enabled {
                        Task {
                            let granted = await NotificationManager.shared.requestSystemPermission()
                            if !granted {
                                appState.notificationsEnabled = false
                                appState.save()
                            } else {
                                NotificationManager.shared.reschedule(appState: appState)
                            }
                        }
                    } else {
                        NotificationManager.shared.cancelAll()
                    }
                }

                if appState.notificationsEnabled {
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(.orange)
                            .frame(width: 20)
                        Text("Streak reminder")
                        Spacer()
                        Text("8:00 PM")
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)

                    HStack {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundStyle(.purple)
                            .frame(width: 20)
                        Text("Daily challenge")
                        Spacer()
                        Text("9:00 AM")
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                }
            } header: {
                Text("Notifications")
            }

            // Account
            Section("Account") {
                HStack {
                    Label("Status", systemImage: "crown.fill")
                    Spacer()
                    Text(appState.isPremium ? "Premium" : "Free")
                        .foregroundStyle(appState.isPremium ? .yellow : .secondary)
                }

                if !appState.isPremium {
                    Button {
                        appState.navigate(to: .paywall)
                    } label: {
                        Label("Upgrade to Premium", systemImage: "star.fill")
                    }
                }

                Button {
                    isRestoring = true
                    Task {
                        await subscriptionManager.restorePurchases()
                        if subscriptionManager.isPremium {
                            appState.isPremium = true
                            appState.save()
                        }
                        isRestoring = false
                    }
                } label: {
                    HStack {
                        Label("Restore Purchases", systemImage: "arrow.clockwise")
                        if isRestoring {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(isRestoring)
            }

            // Stats
            Section("Stats") {
                statRow(icon: "chart.bar.fill", label: "Total Simulations", value: "\(appState.totalSimulations)")
                statRow(icon: "flame.fill", label: "Current Streak", value: "\(appState.currentStreak) days")
                statRow(icon: "trophy.fill", label: "Longest Streak", value: "\(appState.longestStreak) days")
                statRow(icon: "star.fill", label: "Stars Earned", value: "\(campaignManager.totalStars)")
                statRow(icon: "checkmark.seal.fill", label: "Levels Completed", value: "\(campaignManager.completedLevels.count)/\(campaignManager.levels.count)")
            }

            // About
            Section("About") {
                HStack {
                    Label("Version", systemImage: "info.circle")
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        .foregroundStyle(.secondary)
                }

                Button {
                    requestReview()
                } label: {
                    Label("Rate Monte Carlo Tycoon", systemImage: "heart.fill")
                }
            }

            // Data
            Section {
                Button(role: .destructive) {
                    showResetAlert = true
                } label: {
                    Label("Reset All Progress", systemImage: "trash.fill")
                }
            } footer: {
                Text("This will erase all stars, streaks, achievements, and simulation history.")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset Progress?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset Everything", role: .destructive) {
                appState.resetProgress()
                campaignManager.completedLevels.removeAll()
                campaignManager.bestScores.removeAll()
                campaignManager.save()
                achievementManager.reset()
            }
        } message: {
            Text("This will erase all your stars, streaks, achievements, and simulation history. This cannot be undone.")
        }
    }

    private func statRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Label(label, systemImage: icon)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .font(.system(.body, design: .rounded, weight: .medium))
        }
    }
}
