import SwiftUI

struct RatingView: View {
    let rating: Rating

    var body: some View {
        HStack(spacing: AppConstants.Spacing.xSmall) {
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { index in
                    Image(systemName: starName(for: index))
                        .font(.caption2)
                        .foregroundStyle(index < filledStarCount ? AppColor.starFilled : AppColor.starEmpty)
                }
            }
            .accessibilityHidden(true)

            Text(RatingFormatter.string(from: rating.score))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppColor.primaryText)

            Text("(\(CountFormatter.string(from: rating.count)))")
                .font(.caption)
                .foregroundStyle(AppColor.secondaryText)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating \(RatingFormatter.string(from: rating.score)) out of 5, \(rating.count) reviews")
    }

    // MARK: - Private

    private var filledStarCount: Int {
        Int(rating.score.rounded())
    }

    private func starName(for index: Int) -> String {
        index < filledStarCount ? "star.fill" : "star"
    }
}

#Preview {
    RatingView(rating: Rating(score: 4.5, count: 128))
        .padding()
}
