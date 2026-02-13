import SwiftUI

struct SamplePathChart: View {
    let path: PricePath
    let strategyResult: PathResult? // nil = price-only mode
    let height: CGFloat

    init(path: PricePath, strategyResult: PathResult? = nil, height: CGFloat = 180) {
        self.path = path
        self.strategyResult = strategyResult
        self.height = height
    }

    var body: some View {
        Canvas { context, size in
            let prices = path.prices
            guard prices.count > 1 else { return }

            let padding: CGFloat = 12
            let drawWidth = size.width - padding * 2
            let drawHeight = size.height - padding * 2

            // Determine value range across price line and portfolio line
            var minVal = prices.min()!
            var maxVal = prices.max()!

            if let result = strategyResult {
                let portfolioMin = result.portfolioValues.min() ?? minVal
                let portfolioMax = result.portfolioValues.max() ?? maxVal
                // Convert portfolio values to price-scale (portfolio starts at initialCash, price starts at startPrice)
                let scale = path.startPrice / 10_000.0
                minVal = min(minVal, portfolioMin * scale)
                maxVal = max(maxVal, portfolioMax * scale)
            }

            // Add 5% vertical padding
            let range = maxVal - minVal
            minVal -= range * 0.05
            maxVal += range * 0.05
            let valRange = maxVal - minVal
            guard valRange > 0 else { return }

            let dayCount = prices.count

            func xFor(_ day: Int) -> CGFloat {
                padding + drawWidth * CGFloat(day) / CGFloat(dayCount - 1)
            }

            func yFor(_ value: Double) -> CGFloat {
                padding + drawHeight * (1.0 - CGFloat((value - minVal) / valRange))
            }

            // Reference line at starting price (cyan dashed)
            let startY = yFor(path.startPrice)
            var dashPath = Path()
            dashPath.move(to: CGPoint(x: padding, y: startY))
            dashPath.addLine(to: CGPoint(x: size.width - padding, y: startY))
            context.stroke(
                dashPath,
                with: .color(.cyan.opacity(0.4)),
                style: StrokeStyle(lineWidth: 1, dash: [4, 4])
            )

            // Market price line — always cyan
            var priceLine = Path()
            for (day, price) in prices.enumerated() {
                let point = CGPoint(x: xFor(day), y: yFor(price))
                if day == 0 {
                    priceLine.move(to: point)
                } else {
                    priceLine.addLine(to: point)
                }
            }
            context.stroke(priceLine, with: .color(.cyan), lineWidth: 2)

            // Portfolio line + trade markers (if strategy result provided)
            if let result = strategyResult {
                let scale = path.startPrice / 10_000.0 // map portfolio values to price scale
                let portfolioColor: Color = result.isProfitable ? .green : .red

                var portfolioLine = Path()
                for (day, value) in result.portfolioValues.enumerated() {
                    let point = CGPoint(x: xFor(day), y: yFor(value * scale))
                    if day == 0 {
                        portfolioLine.move(to: point)
                    } else {
                        portfolioLine.addLine(to: point)
                    }
                }
                context.stroke(portfolioLine, with: .color(portfolioColor), lineWidth: 2)

                // Trade markers
                for trade in result.trades {
                    let price = trade.price
                    let cx = xFor(trade.day)
                    let cy = yFor(price)

                    let isBuy: Bool
                    switch trade.action {
                    case .buyAll, .buyPercent: isBuy = true
                    case .sellAll, .sellPercent: isBuy = false
                    }

                    let markerColor: Color = isBuy ? .green : .red
                    let markerSize: CGFloat = 6

                    // Draw triangle marker
                    var marker = Path()
                    if isBuy {
                        // Up triangle (buy)
                        marker.move(to: CGPoint(x: cx, y: cy - markerSize))
                        marker.addLine(to: CGPoint(x: cx - markerSize * 0.7, y: cy + markerSize * 0.5))
                        marker.addLine(to: CGPoint(x: cx + markerSize * 0.7, y: cy + markerSize * 0.5))
                    } else {
                        // Down triangle (sell)
                        marker.move(to: CGPoint(x: cx, y: cy + markerSize))
                        marker.addLine(to: CGPoint(x: cx - markerSize * 0.7, y: cy - markerSize * 0.5))
                        marker.addLine(to: CGPoint(x: cx + markerSize * 0.7, y: cy - markerSize * 0.5))
                    }
                    marker.closeSubpath()
                    context.fill(marker, with: .color(markerColor))
                }
            }

            // Y-axis label at start price (cyan to match reference line)
            let startText = Text(String(format: "$%.0f", path.startPrice))
                .font(.system(size: 9, design: .rounded))
                .foregroundStyle(.cyan.opacity(0.7))
            context.draw(
                context.resolve(startText),
                at: CGPoint(x: padding + 2, y: startY - 8),
                anchor: .bottomLeading
            )

            // High price label
            let highVal = prices.max()!
            let highY = yFor(highVal)
            let highText = Text(String(format: "$%.0f", highVal))
                .font(.system(size: 9, design: .rounded))
                .foregroundStyle(.cyan.opacity(0.5))
            context.draw(
                context.resolve(highText),
                at: CGPoint(x: size.width - padding - 2, y: highY + 2),
                anchor: .bottomTrailing
            )

            // Low price label
            let lowVal = prices.min()!
            let lowY = yFor(lowVal)
            let lowText = Text(String(format: "$%.0f", lowVal))
                .font(.system(size: 9, design: .rounded))
                .foregroundStyle(.cyan.opacity(0.5))
            context.draw(
                context.resolve(lowText),
                at: CGPoint(x: size.width - padding - 2, y: lowY - 2),
                anchor: .topTrailing
            )
        }
        .frame(height: height)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
