import Foundation

protocol ProductRepositoryProtocol: Sendable {
    func fetchProducts() async throws -> [Product]
}

final class ProductRepository: ProductRepositoryProtocol, @unchecked Sendable {
    private let bundleLoader: BundleLoader

    nonisolated init(bundleLoader: BundleLoader = BundleLoader()) {
        self.bundleLoader = bundleLoader
    }

    nonisolated func fetchProducts() async throws -> [Product] {
        try await Task.detached(priority: .userInitiated) {
            try self.bundleLoader.loadProducts()
        }.value
    }
}
