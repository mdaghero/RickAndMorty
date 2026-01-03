import Foundation

public struct InfoResponse: Codable, Equatable {
    public let count: Int
    public let pages: Int
    public let next: String?
    public let prev: String?
}
