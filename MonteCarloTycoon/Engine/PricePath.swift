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

    var highPrice: Double { prices.max() ?? 0 }
    var lowPrice: Double { prices.min() ?? 0 }

    var bestDayReturn: Double {
        guard prices.count > 1 else { return 0 }
        var best = -Double.greatestFiniteMagnitude
        for i in 1..<prices.count {
            let r = (prices[i] - prices[i-1]) / prices[i-1]
            if r > best { best = r }
        }
        return best
    }

    var worstDayReturn: Double {
        guard prices.count > 1 else { return 0 }
        var worst = Double.greatestFiniteMagnitude
        for i in 1..<prices.count {
            let r = (prices[i] - prices[i-1]) / prices[i-1]
            if r < worst { worst = r }
        }
        return worst
    }
}
