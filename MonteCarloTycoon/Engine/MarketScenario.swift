import Foundation

struct ShockEvent: Codable, Hashable, Sendable {
    let day: Int
    let magnitude: Double // e.g. -0.20 for a 20% crash
}

struct MarketScenario: Codable, Hashable, Sendable {
    let name: String
    let description: String
    let startPrice: Double
    let annualDrift: Double      // mu: expected annual return (e.g. 0.08 for 8%)
    let annualVolatility: Double // sigma: annual volatility (e.g. 0.20 for 20%)
    let tradingDays: Int         // typically 252
    let shocks: [ShockEvent]

    var dt: Double { 1.0 / Double(tradingDays) }

    static let gentleBull = MarketScenario(
        name: "Gentle Bull",
        description: "A calm, steadily rising market",
        startPrice: 100,
        annualDrift: 0.10,
        annualVolatility: 0.15,
        tradingDays: 252,
        shocks: []
    )

    static let volatile = MarketScenario(
        name: "Wild Ride",
        description: "High volatility, anything can happen",
        startPrice: 100,
        annualDrift: 0.08,
        annualVolatility: 0.35,
        tradingDays: 252,
        shocks: []
    )

    static let crashRecovery = MarketScenario(
        name: "Crash & Recovery",
        description: "A sudden crash followed by slow recovery",
        startPrice: 100,
        annualDrift: 0.05,
        annualVolatility: 0.25,
        tradingDays: 252,
        shocks: [ShockEvent(day: 60, magnitude: -0.25)]
    )

    static let calmWaters = MarketScenario(
        name: "Calm Waters",
        description: "Low volatility, low returns",
        startPrice: 100,
        annualDrift: 0.03,
        annualVolatility: 0.08,
        tradingDays: 252,
        shocks: []
    )

    static let sideways = MarketScenario(
        name: "Sideways Chop",
        description: "Market goes nowhere with lots of noise",
        startPrice: 100,
        annualDrift: 0.0,
        annualVolatility: 0.22,
        tradingDays: 252,
        shocks: []
    )
}
