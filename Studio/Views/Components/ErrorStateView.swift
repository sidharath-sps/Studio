import SwiftUI

struct ErrorStateView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: AppConstants.Spacing.large) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundStyle(AppColor.outOfStock)
                .accessibilityHidden(true)

            Text("Something Went Wrong")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppColor.primaryText)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColor.secondaryText)
                .multilineTextAlignment(.center)

            Button("Try Again", action: retryAction)
                .buttonStyle(.borderedProminent)
                .tint(AppColor.accentBlue)
                .accessibilityLabel("Try again")
        }
        .padding(AppConstants.Padding.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ErrorStateView(message: "Failed to load products.") {}
}
