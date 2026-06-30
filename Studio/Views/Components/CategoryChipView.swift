import SwiftUI

struct CategoryChipView: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? AppColor.chipSelectedText : AppColor.primaryText)
                .padding(.horizontal, AppConstants.Padding.medium)
                .padding(.vertical, AppConstants.Padding.small)
                .background(isSelected ? AppColor.chipSelectedBackground : AppColor.chipBackground)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title) category")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        CategoryChipView(title: "All", isSelected: true, action: {})
        CategoryChipView(title: "Furniture", isSelected: false, action: {})
    }
    .padding()
}
