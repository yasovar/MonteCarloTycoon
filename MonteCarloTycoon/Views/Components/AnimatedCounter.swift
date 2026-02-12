import SwiftUI

struct AnimatedCounter: View {
    let value: Int

    @State private var displayValue: Int = 0

    var body: some View {
        Text("\(displayValue)")
            .contentTransition(.numericText(value: Double(displayValue)))
            .onChange(of: value) { _, newValue in
                withAnimation(.easeOut(duration: 0.8)) {
                    displayValue = newValue
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.8)) {
                    displayValue = value
                }
            }
    }
}
