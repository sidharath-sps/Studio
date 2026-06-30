import Foundation

extension String {
    nonisolated func trimmed() -> String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated func normalized() -> String {
        trimmed()
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    nonisolated func containsIgnoringCase(_ other: String) -> Bool {
        normalized().contains(other.normalized())
    }
}
