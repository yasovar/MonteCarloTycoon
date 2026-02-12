import Foundation

struct PricePath: Identifiable, Sendable {
    let id: Int
    let prices: [Double]

    var finalPrice: Double { prices.last ?? 0 }
    var startPrice: Double { prices.first ?? 0 }

    var totalReturn: Double {
        guard startPrice > 0 else { return 0 }
        return (finalPrice - startPrice) / startPrice
    }

    var maxDrawdown: Double {
        var peak = prices[0]
        var maxDD = 0.0
        for price in prices {
            if price > peak { peak = price }
            let dd = (peak - price) / peak
            if dd > maxDD { maxDD = dd }
        }
        return maxDD
    }

    var isProfitable: Bool { totalReturn > 0 }
}
