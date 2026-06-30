import Foundation
import CryptoKit

enum ImageCacheError: LocalizedError {
    case invalidResponse
    case invalidImageData

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid image response."
        case .invalidImageData:
            return "Unable to decode image data."
        }
    }
}

actor ImageCache {
    static let shared = ImageCache()

    private var memoryCache: [URL: Data] = [:]
    private var memoryCacheOrder: [URL] = []
    private var inFlight: [URL: Task<Data, Error>] = [:]
    private var activeDownloads = 0
    private var downloadWaiters: [CheckedContinuation<Void, Never>] = []

    private let diskCacheDirectory: URL
    private let fileManager = FileManager.default

    private let maxMemoryCacheCount = AppConstants.ImageCache.maxMemoryCount
    private let maxDiskCacheCount = AppConstants.ImageCache.maxDiskCount
    private let maxConcurrentDownloads = AppConstants.ImageCache.maxConcurrentDownloads

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024
        )
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.timeoutIntervalForRequest = 30
        return URLSession(configuration: configuration)
    }()

    private init() {
        let cachesDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        diskCacheDirectory = cachesDirectory.appendingPathComponent(
            AppConstants.ImageCache.directoryName,
            isDirectory: true
        )
        try? fileManager.createDirectory(
            at: diskCacheDirectory,
            withIntermediateDirectories: true
        )
    }

    func data(for url: URL) async -> Data? {
        if let memoryData = memoryCache[url] {
            return memoryData
        }

        guard let diskData = loadFromDisk(url: url) else {
            return nil
        }

        insertIntoMemory(diskData, for: url)
        return diskData
    }

    func loadData(from url: URL) async throws -> Data {
        if let cached = await data(for: url) {
            return cached
        }

        if let existingTask = inFlight[url] {
            return try await existingTask.value
        }

        let downloadTask = makeDownloadTask(for: url)
        inFlight[url] = downloadTask
        monitorCompletion(of: downloadTask, for: url)

        return try await downloadTask.value
    }

    /// Waits for an image even if the calling view task was cancelled earlier.
    func loadDataForDisplay(from url: URL) async -> Data? {
        if let cached = await data(for: url) {
            return cached
        }

        if let existingTask = inFlight[url] {
            return try? await existingTask.value
        }

        return try? await loadData(from: url)
    }

    // MARK: - Private

    private func makeDownloadTask(for url: URL) -> Task<Data, Error> {
        Task<Data, Error>.detached(priority: .utility) {
            await ImageCache.shared.acquireDownloadSlot()
            defer {
                Task { await ImageCache.shared.releaseDownloadSlot() }
            }

            let (data, response) = try await ImageCache.session.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw ImageCacheError.invalidResponse
            }
            return data
        }
    }

    private func insert(_ data: Data, for url: URL) {
        insertIntoMemory(data, for: url)
        saveToDisk(data, for: url)
    }

    private func insertIntoMemory(_ data: Data, for url: URL) {
        if memoryCache[url] == nil {
            memoryCacheOrder.append(url)
        }
        memoryCache[url] = data
        trimMemoryIfNeeded()
    }

    private func monitorCompletion(of task: Task<Data, Error>, for url: URL) {
        Task {
            defer { inFlight[url] = nil }
            guard let data = try? await task.value else { return }
            insert(data, for: url)
        }
    }

    private func diskFileURL(for url: URL) -> URL {
        diskCacheDirectory.appendingPathComponent(cacheFileName(for: url))
    }

    private func cacheFileName(for url: URL) -> String {
        let digest = SHA256.hash(data: Data(url.absoluteString.utf8))
        let hash = digest.map { String(format: "%02x", $0) }.joined()
        return "\(hash).img"
    }

    private func saveToDisk(_ data: Data, for url: URL) {
        let fileURL = diskFileURL(for: url)
        do {
            try data.write(to: fileURL, options: .atomic)
            trimDiskIfNeeded()
        } catch {
            return
        }
    }

    private func loadFromDisk(url: URL) -> Data? {
        let fileURL = diskFileURL(for: url)
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        return try? Data(contentsOf: fileURL)
    }

    private func trimMemoryIfNeeded() {
        while memoryCacheOrder.count > maxMemoryCacheCount {
            let removedURL = memoryCacheOrder.removeFirst()
            memoryCache[removedURL] = nil
        }
    }

    private func trimDiskIfNeeded() {
        guard let files = try? fileManager.contentsOfDirectory(
            at: diskCacheDirectory,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        guard files.count > maxDiskCacheCount else { return }

        let sortedFiles = files.sorted { lhs, rhs in
            let lhsDate = (try? lhs.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate ?? .distantPast
            let rhsDate = (try? rhs.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate ?? .distantPast
            return lhsDate < rhsDate
        }

        let filesToRemove = sortedFiles.prefix(files.count - maxDiskCacheCount)
        for file in filesToRemove {
            try? fileManager.removeItem(at: file)
        }
    }

    private func acquireDownloadSlot() async {
        if activeDownloads < maxConcurrentDownloads {
            activeDownloads += 1
            return
        }

        await withCheckedContinuation { continuation in
            downloadWaiters.append(continuation)
        }
        activeDownloads += 1
    }

    private func releaseDownloadSlot() {
        activeDownloads = max(0, activeDownloads - 1)
        guard !downloadWaiters.isEmpty else { return }
        let next = downloadWaiters.removeFirst()
        next.resume()
    }
}
