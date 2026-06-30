import Foundation

struct SearchEngine: Sendable {
    nonisolated init() {}

    nonisolated func search(products: [Product], query: String) -> [Product] {
        let normalizedQuery = query.normalized()
        guard !normalizedQuery.isEmpty else { return products }

        return products.filter { product in
            product.title.containsIgnoringCase(normalizedQuery)
                || product.description.containsIgnoringCase(normalizedQuery)
                || product.category.displayName.containsIgnoringCase(normalizedQuery)
                || product.brand.containsIgnoringCase(normalizedQuery)
        }
    }
}
