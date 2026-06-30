import Foundation

enum PriceFormatter {
    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    static func string(from price: Double) -> String {
        formatter.string(from: NSNumber(value: price)) ?? String(format: "$%.2f", price)
    }
}

enum RatingFormatter {
    static func string(from score: Double) -> String {
        String(format: "%.1f", score)
    }
}

enum CountFormatter {
    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()

    static func string(from count: Int) -> String {
        formatter.string(from: NSNumber(value: count)) ?? "\(count)"
    }
}
