import SwiftUI

struct StockBadgeView: View {
    let inStock: Bool

    var body: some View {
        Text(inStock ? "In Stock" : "Out of Stock")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, AppConstants.Padding.small)
            .padding(.vertical, AppConstants.Spacing.xSmall)
            .background(inStock ? AppColor.successGreen : AppColor.outOfStock)
            .clipShape(Capsule())
            .accessibilityLabel(inStock ? "In stock" : "Out of stock")
    }
}

#Preview {
    HStack {
        StockBadgeView(inStock: true)
        StockBadgeView(inStock: false)
    }
    .padding()
}
