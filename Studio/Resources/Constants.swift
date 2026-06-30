import CoreGraphics
import Foundation

enum AppConstants {
    enum Padding {
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let horizontal: CGFloat = 16
    }

    enum Spacing {
        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xLarge: CGFloat = 24
    }

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let chip: CGFloat = 20
    }

    enum Card {
        static let radius: CGFloat = 16
        static let imageHeight: CGFloat = 180
    }

    enum Shadow {
        static let radius: CGFloat = 8
        static let yOffset: CGFloat = 2
    }

    enum Animation {
        static let duration: Double = 0.25
    }

    enum Search {
        static let debounceDelay: Duration = .milliseconds(300)
    }

    enum ImageCache {
        nonisolated static let directoryName = "ImageCache"
        nonisolated static let maxMemoryCount = 500
        nonisolated static let maxDiskCount = 2_000
        nonisolated static let maxConcurrentDownloads = 6
    }
}
