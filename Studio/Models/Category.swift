import Foundation

enum Category: String, Codable, CaseIterable, Hashable, Sendable {
    case homeDecor = "Home Decor"
    case storage = "Storage"
    case furniture = "Furniture"
    case kitchen = "Kitchen"
    case office = "Office"
    case pottery = "Pottery"

    nonisolated var displayName: String { rawValue }
}

extension Category {
    static let filterOptions: [Category?] = [nil] + allCases.map { Optional($0) }

    nonisolated static func displayName(for category: Category?) -> String {
        category?.displayName ?? "All"
    }
}
