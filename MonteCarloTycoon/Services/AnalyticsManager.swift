import Foundation
import OSLog

final class AnalyticsManager: Sendable {
    static let shared = AnalyticsManager()
    private let logger = Logger(subsystem: "com.montecarlotycoon", category: "analytics")

    private init() {}

    func log(_ event: String, parameters: [String: String] = [:]) {
        var message = "[\(event)]"
        if !parameters.isEmpty {
            let params = parameters.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
            message += " \(params)"
        }
        logger.info("\(message)")
    }

    // MARK: - Convenience

    func logSimulationStarted(levelId: String) {
        log("simulation_started", parameters: ["level": levelId])
    }

    func logSimulationCompleted(levelId: String, score: Int, stars: Int) {
        log("simulation_completed", parameters: [
            "level": levelId,
            "score": "\(score)",
            "stars": "\(stars)"
        ])
    }

    func logLevelUnlocked(levelId: String) {
        log("level_unlocked", parameters: ["level": levelId])
    }

    func logPaywallShown() {
        log("paywall_shown")
    }

    func logPurchaseCompleted(productId: String) {
        log("purchase_completed", parameters: ["product": productId])
    }
}
