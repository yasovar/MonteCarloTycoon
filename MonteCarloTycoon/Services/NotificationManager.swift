import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()

    @Published var isAuthorized: Bool = false
    @Published var showPrePermissionPrompt: Bool = false

    private let center = UNUserNotificationCenter.current()

    private init() {
        Task { await checkStatus() }
    }

    func checkStatus() async {
        let settings = await center.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    func requestPermissionIfNeeded() {
        Task {
            let settings = await center.notificationSettings()
            switch settings.authorizationStatus {
            case .notDetermined:
                showPrePermissionPrompt = true
            case .authorized:
                isAuthorized = true
            default:
                isAuthorized = false
            }
        }
    }

    func requestSystemPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            return granted
        } catch {
            return false
        }
    }

    func scheduleStreakReminder(currentStreak: Int, lastPlayedDate: String) {
        let today = AppState.todayString()
        guard lastPlayedDate != today else { return } // Already played today

        let content = UNMutableNotificationContent()
        content.title = currentStreak > 0 ? "Don't lose your \(currentStreak)-day streak!" : "Time to trade!"
        content.body = currentStreak > 0
            ? "Run a simulation today to keep your streak alive."
            : "Open Monte Carlo Tycoon and start building your streak."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = 20 // 8 PM
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "streak_reminder", content: content, trigger: trigger)

        center.add(request)
    }

    func scheduleDailyChallengeReminder() {
        let content = UNMutableNotificationContent()
        content.title = "New Daily Challenge"
        content.body = "A fresh market scenario is waiting for you."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = 9 // 9 AM
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "daily_challenge", content: content, trigger: trigger)

        center.add(request)
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    func reschedule(appState: AppState) {
        guard appState.notificationsEnabled, isAuthorized else { return }
        cancelAll()
        scheduleStreakReminder(
            currentStreak: appState.currentStreak,
            lastPlayedDate: appState.lastPlayedDate
        )
        scheduleDailyChallengeReminder()
    }
}
