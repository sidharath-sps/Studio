import SwiftUI

struct EmptyStateView: View {
    var title: String = "No Products Found"
    var message: String = "Try adjusting your search or category filter."

    var body: some View {
        VStack(spacing: AppConstants.Spacing.medium) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(AppColor.secondaryText)
                .accessibilityHidden(true)

            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppColor.primaryText)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColor.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(AppConstants.Padding.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(message)")
    }
}

#Preview {
    EmptyStateView()
}
