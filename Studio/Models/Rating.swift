import Foundation

struct Rating: Codable, Hashable, Sendable {
    let score: Double
    let count: Int
}
