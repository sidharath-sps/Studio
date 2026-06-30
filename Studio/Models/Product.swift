import Foundation

struct Product: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let description: String
    let category: Category
    let brand: String
    let price: Double
    let rating: Rating
    let imageURL: String
    let inStock: Bool
}
