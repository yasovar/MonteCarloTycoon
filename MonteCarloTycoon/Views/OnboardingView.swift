import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @State private var currentStep = 0

    var onComplete: (() -> Void)? = nil

    private let steps: [(icon: String, title: String, description: String)] = [
        ("chart.line.uptrend.xyaxis", "Monte Carlo Simulation",
         "Watch 500 possible futures unfold simultaneously. Green lines profit, red lines lose."),
        ("slider.horizontal.3", "Build Strategies",
         "Create trading rules like 'Buy when price drops 5%' and test them across hundreds of scenarios."),
        ("star.fill", "Earn Stars",
         "Score points for returns, risk management, and consistency. Earn up to 3 stars per level."),
        ("crown.fill", "Become a Tycoon",
         "Master all market conditions — from gentle bulls to violent crashes — and prove your strategy works.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentStep) {
                ForEach(0..<steps.count, id: \.self) { index in
                    VStack(spacing: 24) {
                        Spacer()

                        Image(systemName: steps[index].icon)
                            .font(.system(size: 72))
                            .foregroundStyle(.blue)

                        Text(steps[index].title)
                            .font(.system(.title, design: .rounded, weight: .bold))
                            .multilineTextAlignment(.center)

                        Text(steps[index].description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button {
                if currentStep < steps.count - 1 {
                    withAnimation { currentStep += 1 }
                } else {
                    appState.hasCompletedOnboarding = true
                    appState.save()
                    if let onComplete {
                        onComplete()
                    } else {
                        appState.popToRoot()
                    }
                }
            } label: {
                Text(currentStep < steps.count - 1 ? "Next" : "Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
        .background(Color(.systemGroupedBackground))
    }
}
