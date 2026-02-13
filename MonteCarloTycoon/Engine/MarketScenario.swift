import Foundation

struct ShockEvent: Codable, Hashable, Sendable {
    let day: Int
    let magnitude: Double // e.g. -0.20 for a 20% crash
}

struct MarketRegime: Codable, Hashable, Sendable {
    let name: String           // "Bull Phase", "Panic"
    let startDay: Int          // inclusive
    let endDay: Int            // inclusive
    let annualDrift: Double
    let annualVolatility: Double
}

struct JumpProcess: Codable, Hashable, Sendable {
    let annualArrivalRate: Double  // lambda (e.g. 3.0 = ~3 jumps/year)
    let meanJumpSize: Double       // mean log-jump (e.g. -0.06 = avg -6%)
    let jumpVolatility: Double     // std dev of log-jump (e.g. 0.08)
}

struct MarketScenario: Codable, Hashable, Sendable {
    let name: String
    let description: String
    let startPrice: Double
    let annualDrift: Double      // mu: expected annual return (e.g. 0.08 for 8%)
    let annualVolatility: Double // sigma: annual volatility (e.g. 0.20 for 20%)
    let tradingDays: Int         // typically 252
    let shocks: [ShockEvent]
    let regimes: [MarketRegime]?
    let jumpProcess: JumpProcess?

    init(
        name: String,
        description: String,
        startPrice: Double,
        annualDrift: Double,
        annualVolatility: Double,
        tradingDays: Int,
        shocks: [ShockEvent],
        regimes: [MarketRegime]? = nil,
        jumpProcess: JumpProcess? = nil
    ) {
        self.name = name
        self.description = description
        self.startPrice = startPrice
        self.annualDrift = annualDrift
        self.annualVolatility = annualVolatility
        self.tradingDays = tradingDays
        self.shocks = shocks
        self.regimes = regimes
        self.jumpProcess = jumpProcess
    }

    var dt: Double { 1.0 / Double(tradingDays) }

    /// Returns (drift, volatility) for a given day, using regime overrides or base parameters
    func parameters(forDay day: Int) -> (drift: Double, volatility: Double) {
        guard let regimes else {
            return (annualDrift, annualVolatility)
        }
        for regime in regimes where day >= regime.startDay && day <= regime.endDay {
            return (regime.annualDrift, regime.annualVolatility)
        }
        return (annualDrift, annualVolatility)
    }

    var regimeDescription: String? {
        guard let regimes, !regimes.isEmpty else { return nil }
        return regimes.map { regime in
            "\(regime.name) (days \(regime.startDay)-\(regime.endDay))"
        }.joined(separator: " → ")
    }

    var jumpDescription: String? {
        guard let jumpProcess else { return nil }
        let jumpsPerYear = Int(jumpProcess.annualArrivalRate)
        let avgSize = Int(abs(jumpProcess.meanJumpSize) * 100)
        return "Random shocks possible (~\(jumpsPerYear)/year, avg \(avgSize)% move)"
    }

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
        name: "Volatile Market",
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

    static let bearMarket = MarketScenario(
        name: "Bear Market",
        description: "A persistent downtrend — survival is the goal",
        startPrice: 100,
        annualDrift: -0.15,
        annualVolatility: 0.28,
        tradingDays: 252,
        shocks: []
    )

    static let doubleDip = MarketScenario(
        name: "Double Dip",
        description: "Two crashes in one year — timing matters",
        startPrice: 100,
        annualDrift: 0.02,
        annualVolatility: 0.22,
        tradingDays: 252,
        shocks: [
            ShockEvent(day: 50, magnitude: -0.18),
            ShockEvent(day: 170, magnitude: -0.15)
        ]
    )

    static let bubbleBurst = MarketScenario(
        name: "Bubble & Burst",
        description: "A massive rally followed by a devastating crash",
        startPrice: 100,
        annualDrift: 0.25,
        annualVolatility: 0.30,
        tradingDays: 252,
        shocks: [ShockEvent(day: 180, magnitude: -0.40)]
    )

    static let meltUp = MarketScenario(
        name: "Melt Up",
        description: "An accelerating rally that feels too good to be true",
        startPrice: 100,
        annualDrift: 0.40,
        annualVolatility: 0.25,
        tradingDays: 252,
        shocks: []
    )

    static let flashCrash = MarketScenario(
        name: "Flash Crash",
        description: "A sudden one-day crash followed by rapid recovery",
        startPrice: 100,
        annualDrift: 0.08,
        annualVolatility: 0.18,
        tradingDays: 252,
        shocks: [ShockEvent(day: 100, magnitude: -0.30)]
    )

    static let whipsaw = MarketScenario(
        name: "Whipsaw",
        description: "Violent swings in both directions — the market fakes you out",
        startPrice: 100,
        annualDrift: 0.0,
        annualVolatility: 0.40,
        tradingDays: 252,
        shocks: [
            ShockEvent(day: 60, magnitude: -0.15),
            ShockEvent(day: 120, magnitude: 0.20),
            ShockEvent(day: 180, magnitude: -0.18)
        ]
    )

    static let slowBleed = MarketScenario(
        name: "Slow Bleed",
        description: "A quiet, grinding decline — death by a thousand cuts",
        startPrice: 100,
        annualDrift: -0.20,
        annualVolatility: 0.12,
        tradingDays: 252,
        shocks: []
    )

    static let rollerCoaster = MarketScenario(
        name: "Roller Coaster",
        description: "Multiple big swings — buckle up",
        startPrice: 100,
        annualDrift: 0.05,
        annualVolatility: 0.32,
        tradingDays: 252,
        shocks: [
            ShockEvent(day: 40, magnitude: -0.20),
            ShockEvent(day: 100, magnitude: 0.15),
            ShockEvent(day: 160, magnitude: -0.22),
            ShockEvent(day: 220, magnitude: 0.12)
        ]
    )

    static let blackSwan = MarketScenario(
        name: "Black Swan",
        description: "A normal market suddenly hit by an unprecedented crash",
        startPrice: 100,
        annualDrift: 0.10,
        annualVolatility: 0.15,
        tradingDays: 252,
        shocks: [ShockEvent(day: 150, magnitude: -0.45)]
    )

    static let longBull = MarketScenario(
        name: "Long Bull",
        description: "A two-year bull run with higher stakes",
        startPrice: 100,
        annualDrift: 0.12,
        annualVolatility: 0.20,
        tradingDays: 504,
        shocks: [ShockEvent(day: 300, magnitude: -0.15)]
    )

    // MARK: - Regime-Switching + Jump-Diffusion Scenarios

    static let regimeShift = MarketScenario(
        name: "Regime Shift",
        description: "The market flips from bull to bear mid-year — adapt or lose",
        startPrice: 100,
        annualDrift: 0.05,       // base drift (overridden by regimes)
        annualVolatility: 0.20,  // base vol (overridden by regimes)
        tradingDays: 252,
        shocks: [],
        regimes: [
            MarketRegime(name: "Bull Phase", startDay: 1, endDay: 126,
                         annualDrift: 0.20, annualVolatility: 0.12),
            MarketRegime(name: "Bear Phase", startDay: 127, endDay: 252,
                         annualDrift: -0.15, annualVolatility: 0.30)
        ]
    )

    static let jumpZone = MarketScenario(
        name: "Jump Zone",
        description: "Normal market with random crash events — no two runs are alike",
        startPrice: 100,
        annualDrift: 0.08,
        annualVolatility: 0.18,
        tradingDays: 252,
        shocks: [],
        jumpProcess: JumpProcess(
            annualArrivalRate: 3.0,
            meanJumpSize: -0.06,
            jumpVolatility: 0.08
        )
    )

    static let perfectStormScenario = MarketScenario(
        name: "Perfect Storm",
        description: "Regime changes AND random shocks — the ultimate test",
        startPrice: 100,
        annualDrift: 0.05,
        annualVolatility: 0.20,
        tradingDays: 252,
        shocks: [],
        regimes: [
            MarketRegime(name: "Calm", startDay: 1, endDay: 84,
                         annualDrift: 0.10, annualVolatility: 0.12),
            MarketRegime(name: "Turbulence", startDay: 85, endDay: 168,
                         annualDrift: -0.10, annualVolatility: 0.35),
            MarketRegime(name: "Recovery", startDay: 169, endDay: 252,
                         annualDrift: 0.15, annualVolatility: 0.22)
        ],
        jumpProcess: JumpProcess(
            annualArrivalRate: 2.0,
            meanJumpSize: -0.06,
            jumpVolatility: 0.08
        )
    )

    var durationDescription: String {
        if tradingDays == 252 { return "1 year" }
        if tradingDays == 126 { return "6 months" }
        return "\(tradingDays / 21) months"
    }

    var volatilityExplanation: String {
        let pct = Int(annualVolatility * 100)
        switch annualVolatility {
        case ..<0.12: return "Annual volatility \(pct)% — prices stay close to the trend, few surprises"
        case ..<0.22: return "Annual volatility \(pct)% — prices swing moderately, expect some ups and downs"
        case ..<0.30: return "Annual volatility \(pct)% — big price swings, the market moves fast"
        default: return "Annual volatility \(pct)% — extreme swings, anything can happen on any day"
        }
    }

    var driftExplanation: String {
        if annualDrift > 0.05 {
            return "The market tends to rise over time"
        } else if annualDrift < -0.05 {
            return "The market tends to fall over time"
        } else {
            return "The market has no strong direction"
        }
    }
}
