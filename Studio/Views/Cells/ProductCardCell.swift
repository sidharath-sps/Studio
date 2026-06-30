import SwiftUI

struct ProductCardCell: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            productImage
            detailsSection
        }
        .cardStyle()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(product.title), \(product.category.displayName), \(PriceFormatter.string(from: product.price))")
    }

    // MARK: - Sections

    private var productImage: some View {
        CachedAsyncImage(url: URL(string: product.imageURL))
        .id(product.imageURL)
        .frame(height: AppConstants.Card.imageHeight)
        .frame(maxWidth: .infinity)
        .clipped()
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: AppConstants.Card.radius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: AppConstants.Card.radius
            )
        )
        .accessibilityHidden(true)
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.small) {
            HStack {
                categoryLabel
                Spacer()
                StockBadgeView(inStock: product.inStock)
            }

            Text(product.title)
                .font(.headline)
                .foregroundStyle(AppColor.primaryText)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(product.description)
                .font(.subheadline)
                .foregroundStyle(AppColor.secondaryText)
                .lineLimit(2)

            HStack(alignment: .center) {
                RatingView(rating: product.rating)
                Spacer()
                PriceView(price: product.price)
            }
        }
        .padding(AppConstants.Padding.medium)
    }

    private var categoryLabel: some View {
        Text(product.category.displayName.uppercased())
            .font(.caption2.weight(.semibold))
            .foregroundStyle(AppColor.accentBlue)
            .tracking(0.5)
    }
}

#Preview {
    ProductCardCell(
        product: Product(
            id: "preview-1",
            title: "Modern Accent Chair",
            description: "A beautifully crafted chair perfect for your living space.",
            category: .furniture,
            brand: "West Elm",
            price: 349.99,
            rating: Rating(score: 4.7, count: 234),
            imageURL: "https://picsum.photos/seed/preview1/400/300",
            inStock: true
        )
    )
    .padding()
}
