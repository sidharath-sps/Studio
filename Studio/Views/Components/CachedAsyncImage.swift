import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct CachedAsyncImage: View {
    let url: URL?

    var body: some View {
        Group {
            if let url {
                CachedAsyncImageContent(url: url)
            } else {
                failureView
            }
        }
    }

    private var failureView: some View {
        Rectangle()
            .fill(AppColor.chipBackground)
            .overlay {
                Image(systemName: "photo")
                    .font(.title)
                    .foregroundStyle(AppColor.secondaryText)
            }
    }
}

// MARK: - Content Loader

private struct CachedAsyncImageContent: View {
    let url: URL

    @State private var image: Image?
    @State private var didFail = false

    var body: some View {
        Group {
            if let image {
                image
                    .resizable()
                    .scaledToFill()
            } else if didFail {
                failureView
            } else {
                placeholderView
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    // MARK: - Private

    private func loadImage() async {
        if await displayCachedImageIfAvailable() {
            return
        }

        didFail = false

        guard let data = await ImageCache.shared.loadDataForDisplay(from: url) else {
            if !Task.isCancelled {
                didFail = true
            }
            return
        }

        guard !Task.isCancelled else { return }

        guard let loadedImage = Self.makeImage(from: data) else {
            didFail = true
            return
        }

        image = loadedImage
        didFail = false
    }

    @discardableResult
    private func displayCachedImageIfAvailable() async -> Bool {
        guard let cachedData = await ImageCache.shared.data(for: url),
              let cachedImage = Self.makeImage(from: cachedData) else {
            return false
        }

        image = cachedImage
        didFail = false
        return true
    }

    private static func makeImage(from data: Data) -> Image? {
        #if canImport(UIKit)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #elseif canImport(AppKit)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
        #else
        return nil
        #endif
    }

    private var placeholderView: some View {
        Rectangle()
            .fill(AppColor.chipBackground)
            .overlay {
                ProgressView()
                    .tint(AppColor.accentBlue)
            }
    }

    private var failureView: some View {
        Rectangle()
            .fill(AppColor.chipBackground)
            .overlay {
                Image(systemName: "photo")
                    .font(.title)
                    .foregroundStyle(AppColor.secondaryText)
            }
    }
}

#Preview {
    CachedAsyncImage(url: URL(string: "https://picsum.photos/seed/preview1/400/300"))
        .frame(height: AppConstants.Card.imageHeight)
        .padding()
}
