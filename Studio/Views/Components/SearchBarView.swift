import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    var placeholder: String = "Search products..."

    var body: some View {
        HStack(spacing: AppConstants.Spacing.small) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColor.secondaryText)
                .accessibilityHidden(true)

            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .foregroundStyle(AppColor.primaryText)
                .tint(AppColor.accentBlue)
                .focused(isFocused)
                .autocorrectionDisabled()
                #if os(iOS)
                .textInputAutocapitalization(.never)
                #endif
                .accessibilityLabel("Search products")

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColor.secondaryText)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, AppConstants.Padding.medium)
        .padding(.vertical, AppConstants.Padding.small + 2)
        .background(AppColor.searchBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.CornerRadius.medium))
    }
}

#Preview {
    @Previewable @State var text = ""
    @Previewable @FocusState var isFocused: Bool
    SearchBarView(text: $text, isFocused: $isFocused)
        .padding()
}
