import SwiftUI

struct GlowButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var isGlowing = false

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(.headline, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(color, in: RoundedRectangle(cornerRadius: 14))
                .foregroundStyle(.white)
                .shadow(color: color.opacity(isGlowing ? 0.6 : 0.2), radius: isGlowing ? 12 : 4)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isGlowing = true
            }
        }
    }
}
