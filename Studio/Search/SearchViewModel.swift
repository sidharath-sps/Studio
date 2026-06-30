import Foundation
import Observation

@Observable
@MainActor
final class SearchViewModel {
    private(set) var searchText = ""
    private(set) var debouncedSearchText = ""

    private var debounceTask: Task<Void, Never>?
    var onDebouncedSearchChange: ((String) -> Void)?

    func updateSearchText(_ text: String) {
        searchText = text
        debounceTask?.cancel()

        debounceTask = Task {
            try? await Task.sleep(for: AppConstants.Search.debounceDelay)
            guard !Task.isCancelled else { return }
            debouncedSearchText = text.normalized()
            onDebouncedSearchChange?(debouncedSearchText)
        }
    }

    func clearSearch() {
        searchText = ""
        debouncedSearchText = ""
        debounceTask?.cancel()
        onDebouncedSearchChange?("")
    }
}
