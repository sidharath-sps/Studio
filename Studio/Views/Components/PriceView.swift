import SwiftUI

struct PriceView: View {
    let price: Double

    var body: some View {
        Text(PriceFormatter.string(from: price))
            .font(.title3.weight(.bold))
            .foregroundStyle(AppColor.accentBlue)
            .accessibilityLabel("Price \(PriceFormatter.string(from: price))")
    }
}

#Preview {
    PriceView(price: 149.99)
        .padding()
}
