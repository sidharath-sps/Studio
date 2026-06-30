import Foundation

struct BundleLoader: Sendable {
    enum LoaderError: LocalizedError {
        case fileNotFound(String)
        case decodingFailed(Error)

        var errorDescription: String? {
            switch self {
            case .fileNotFound(let name):
                return "Could not find \(name) in the app bundle."
            case .decodingFailed(let error):
                return "Failed to decode products: \(error.localizedDescription)"
            }
        }
    }

    private let bundle: Bundle
    private let filename: String

    nonisolated init(bundle: Bundle = .main, filename: String = "items") {
        self.bundle = bundle
        self.filename = filename
    }

    nonisolated func loadProducts() throws -> [Product] {
        guard let url = bundle.url(forResource: filename, withExtension: "json") else {
            throw LoaderError.fileNotFound("\(filename).json")
        }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw LoaderError.decodingFailed(error)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([Product].self, from: data)
        } catch {
            throw LoaderError.decodingFailed(error)
        }
    }
}
