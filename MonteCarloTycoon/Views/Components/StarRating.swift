import SwiftUI

struct StarRating: View {
    let stars: Int
    let maxStars: Int

    init(stars: Int, maxStars: Int = 3) {
        self.stars = stars
        self.maxStars = maxStars
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxStars, id: \.self) { star in
                Image(systemName: star <= stars ? "star.fill" : "star")
                    .foregroundStyle(star <= stars ? .yellow : .gray.opacity(0.3))
            }
        }
    }
}
