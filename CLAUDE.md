# Monte Carlo Tycoon — Project Guide

## Overview

A gamified Monte Carlo simulation app where users build trading strategies and watch them play out across 500 simulated futures. Green lines = profitable, Red = losing. Earn stars by mastering risk-adjusted returns across different market scenarios.

## Architecture

### Core Loop
1. User picks a campaign level (market scenario + preset strategy)
2. Taps SIMULATE → 500 GBM price paths generate off-thread
3. Strategy executes on each path → portfolio values tracked
4. Chart animates progressive reveal (Canvas, not Swift Charts)
5. Scoring engine rates Return (0-40) + Risk (0-30) + Consistency (0-30)
6. Stars awarded: 1★ ≥ 40, 2★ ≥ 65, 3★ ≥ 85

### Key Technical Decisions

| Decision | Choice | Reason |
|----------|--------|--------|
| Chart rendering | `Canvas` (Core Graphics) | Swift Charts can't handle 500 series |
| Price paths | GBM + Box-Muller | Industry standard, always positive, fast |
| Animation | `@Published currentRevealStep: Int` | Single state drives entire animation |
| Strategy system | Condition → Action pairs (max 5) | Simple for users, expressive enough |
| Scoring | Weighted composite (return + risk + consistency) | Rewards risk-adjusted thinking |
| Persistence | SwiftData | Native, zero dependencies |
| Levels | Static definitions in CampaignManager | Simple, expandable later to JSON |
| Concurrency | `actor SimulationEngine` | Off-main-thread generation, Swift 6 safe |

### Project Structure
```
MonteCarloTycoon/
├── App/                    # @main entry, AppState (nav + premium + daily limits)
├── Engine/                 # SimulationEngine (GBM actor), PricePath, MarketScenario,
│                           # StrategyExecutor, ScoringEngine
├── Strategy/               # StrategyDefinition, StrategyRule, RuleCondition, Presets
├── Campaign/               # CampaignManager, LevelDefinition
├── Game/                   # GameSession (orchestrator), GameResult
├── Views/
│   ├── Simulation/         # PathChartView (Canvas), SimulationView, HUD, ResultsView
│   ├── Strategy/           # StrategyBuilderView, RuleCardView, StrategyPreviewView
│   ├── Campaign/           # CampaignMapView, LevelDetailView
│   └── Components/         # StatCard, StarRating, AnimatedCounter, GlowButton
├── Services/               # SubscriptionManager (StoreKit 2), AnalyticsManager (OSLog)
└── Persistence/            # PlayerProgress (SwiftData)
```

## Development

### Build & Run
```bash
cd MonteCarloTycoon
xcodegen generate
open MonteCarloTycoon.xcodeproj
# Or use XcodeBuildMCP: build_run_sim
```

### Key Files to Know
- **SimulationEngine.swift** — GBM path generation (actor, Box-Muller transform)
- **PathChartView.swift** — Canvas rendering of 500 paths (stride optimization during animation)
- **GameSession.swift** — Orchestrates one simulation run (generate → execute → animate → score)
- **StrategyExecutor.swift** — Applies strategy rules to price paths, tracks portfolio
- **ScoringEngine.swift** — Composite scoring: return (40) + risk (30) + consistency (30)
- **CampaignManager.swift** — Level definitions and progression tracking

### GBM Formula
```
S(t+dt) = S(t) * exp((mu - sigma²/2) * dt + sigma * sqrt(dt) * Z)
```
Where Z ~ N(0,1) via Box-Muller transform.

### Performance Notes
- 500 paths × 252 days = 126K price points — runs in <50ms on actor
- Chart draws every 3rd path during animation (166 lines) for 60fps
- After animation completes: all 500 at 0.08 alpha for the fan effect
- Canvas is GPU-accelerated — handles this easily

### Coding Conventions
- SwiftUI declarative patterns throughout
- Swift 6 strict concurrency (actor for engine, @MainActor for ViewModels)
- async/await for all async work
- Composition over inheritance
- Small, focused views

### Campaign Levels
- **Chapter 1** (Free): Gentle Bull — Buy & Hold, Dip Buyer, Take Profits
- **Chapter 2** (Free): Volatility — Wild Ride, Calm Waters
- **Chapter 3+** (Premium): Crashes, sideways, bull runs

### Scoring Breakdown
- **Return Score (0-40)**: median return vs level target
- **Risk Score (0-30)**: lower avg max drawdown = better (0% DD → 30pts, 50% DD → 0pts)
- **Consistency Score (0-30)**: win rate × 30

### Phase Roadmap
1. **Phase 1 (Current)**: Playable MVP — campaign, preset strategies, chart, scoring
2. **Phase 2**: Strategy Builder, paywall, onboarding, SwiftData persistence
3. **Phase 3**: Daily challenges, achievements, GameCenter, sound/haptics
