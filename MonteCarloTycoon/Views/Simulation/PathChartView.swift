import SwiftUI

struct PathChartView: View {
    let pathResults: [PathResult]
    let revealStep: Int
    let totalSteps: Int

    var body: some View {
        Canvas { context, size in
            guard !pathResults.isEmpty else { return }

            let visibleDays = min(revealStep, totalSteps)
            guard visibleDays > 1 else { return }

            // Find price range across all visible data
            var minPrice = Double.greatestFiniteMagnitude
            var maxPrice = -Double.greatestFiniteMagnitude

            let stride = revealStep < totalSteps ? 3 : 1 // draw every 3rd during animation
            let indices = Swift.stride(from: 0, to: pathResults.count, by: stride)

            for i in indices {
                let values = pathResults[i].portfolioValues
                for day in 0..<visibleDays {
                    guard day < values.count else { break }
                    minPrice = min(minPrice, values[day])
                    maxPrice = max(maxPrice, values[day])
                }
            }

            guard maxPrice > minPrice else { return }

            let padding: CGFloat = 8
            let drawWidth = size.width - padding * 2
            let drawHeight = size.height - padding * 2
            let priceRange = maxPrice - minPrice

            let alpha: Double = revealStep >= totalSteps ? 0.08 : 0.15

            for i in indices {
                let result = pathResults[i]
                let values = result.portfolioValues
                let color: Color = result.isProfitable ? .green : .red

                var path = Path()
                for day in 0..<visibleDays {
                    guard day < values.count else { break }
                    let x = padding + drawWidth * CGFloat(day) / CGFloat(totalSteps)
                    let y = padding + drawHeight * (1.0 - CGFloat((values[day] - minPrice) / priceRange))

                    if day == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }

                context.stroke(
                    path,
                    with: .color(color.opacity(alpha)),
                    lineWidth: 0.8
                )
            }

            // Draw start price line
            let startY = padding + drawHeight * (1.0 - CGFloat((10_000 - minPrice) / priceRange))
            if startY > padding && startY < size.height - padding {
                var dashPath = Path()
                dashPath.move(to: CGPoint(x: padding, y: startY))
                dashPath.addLine(to: CGPoint(x: size.width - padding, y: startY))
                context.stroke(
                    dashPath,
                    with: .color(.white.opacity(0.3)),
                    style: StrokeStyle(lineWidth: 1, dash: [5, 5])
                )
            }
        }
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
