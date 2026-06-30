import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class ProductListViewModel {
    private(set) var viewState: ViewState = .loading
    private(set) var displayedProducts: [Product] = []
    private(set) var selectedCategory: Category?
    private(set) var sortOption: SortOption = .relevance

    let searchViewModel = SearchViewModel()

    private var allProducts: [Product] = []
    private let repository: ProductRepositoryProtocol
    private let searchEngine: SearchEngine

    init(
        repository: ProductRepositoryProtocol? = nil,
        searchEngine: SearchEngine? = nil
    ) {
        self.repository = repository ?? ProductRepository()
        self.searchEngine = searchEngine ?? SearchEngine()
        searchViewModel.onDebouncedSearchChange = { [weak self] _ in
            self?.applyFiltersAndSort()
            self?.updateViewStateForResults()
        }
    }

    func loadProducts() async {
        viewState = .loading

        do {
            let products = try await repository.fetchProducts()
            allProducts = products
            applyFiltersAndSort()
            viewState = displayedProducts.isEmpty ? .empty : .loaded
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func selectCategory(_ category: Category?) {
        selectedCategory = category
        applyFiltersAndSort()
        updateViewStateForResults()
    }

    func selectSortOption(_ option: SortOption) {
        sortOption = option
        applyFiltersAndSort()
        updateViewStateForResults()
    }

    func onSearchTextChanged(_ text: String) {
        searchViewModel.updateSearchText(text)
    }

    var searchTextBinding: Binding<String> {
        Binding(
            get: { self.searchViewModel.searchText },
            set: { self.onSearchTextChanged($0) }
        )
    }

    func retry() async {
        await loadProducts()
    }

    // MARK: - Private

    private func applyFiltersAndSort() {
        var results = allProducts

        if let selectedCategory {
            results = results.filter { $0.category == selectedCategory }
        }

        results = searchEngine.search(
            products: results,
            query: searchViewModel.debouncedSearchText
        )

        displayedProducts = sort(products: results)
    }

    private func sort(products: [Product]) -> [Product] {
        switch sortOption {
        case .relevance:
            return products
        case .priceLowToHigh:
            return products.sorted { $0.price < $1.price }
        case .priceHighToLow:
            return products.sorted { $0.price > $1.price }
        case .highestRated:
            return products.sorted { $0.rating.score > $1.rating.score }
        }
    }

    private func updateViewStateForResults() {
        guard case .error = viewState else {
            viewState = displayedProducts.isEmpty ? .empty : .loaded
            return
        }
    }
}
