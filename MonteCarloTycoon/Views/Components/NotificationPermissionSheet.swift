import SwiftUI

struct NotificationPermissionSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "bell.badge.fill")
                .font(.system(size: 56))
                .foregroundStyle(.blue)
                .symbolEffect(.bounce, isActive: true)

            Text("Stay in the Game")
                .font(.system(.title2, design: .rounded, weight: .bold))

            VStack(alignment: .leading, spacing: 16) {
                benefitRow(
                    icon: "flame.fill",
                    color: .orange,
                    title: "Streak Reminders",
                    detail: "We'll nudge you before your streak expires"
                )
                benefitRow(
                    icon: "calendar.badge.clock",
                    color: .purple,
                    title: "Daily Challenge Alerts",
                    detail: "Get notified when a new challenge drops"
                )
            }
            .padding(.horizontal, 32)

            Text("We'll only send 1-2 notifications per day")
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    Task {
                        let granted = await NotificationManager.shared.requestSystemPermission()
                        if granted {
                            appState.notificationsEnabled = true
                            appState.save()
                            NotificationManager.shared.reschedule(appState: appState)
                        }
                        dismiss()
                    }
                } label: {
                    Text("Enable Notifications")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)

                Button {
                    dismiss()
                } label: {
                    Text("Not Now")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func benefitRow(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
