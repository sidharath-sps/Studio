import Foundation

enum SortOption: String, CaseIterable, Identifiable, Sendable {
    case relevance = "Relevance"
    case priceLowToHigh = "Price Low → High"
    case priceHighToLow = "Price High → Low"
    case highestRated = "Highest Rated"

    var id: String { rawValue }
}
