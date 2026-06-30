import SwiftUI

extension View {
    func cardStyle() -> some View {
        self
            .background(AppColor.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppConstants.Card.radius))
            .shadow(
                color: AppColor.shadow,
                radius: AppConstants.Shadow.radius,
                x: 0,
                y: AppConstants.Shadow.yOffset
            )
    }

    func screenBackground() -> some View {
        background(AppColor.background.ignoresSafeArea())
    }

    func dismissKeyboardOnTap(isFocused: FocusState<Bool>.Binding) -> some View {
        simultaneousGesture(
            TapGesture().onEnded { _ in
                isFocused.wrappedValue = false
            }
        )
    }
}
