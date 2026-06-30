import SwiftUI

struct LoadingView: View {
    var message: String = "Loading products..."

    var body: some View {
        VStack(spacing: AppConstants.Spacing.large) {
            ProgressView()
                .controlSize(.large)
                .tint(AppColor.accentBlue)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColor.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

#Preview {
    LoadingView()
}
