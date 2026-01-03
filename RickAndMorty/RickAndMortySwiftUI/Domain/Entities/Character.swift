import Foundation


public struct Character: Identifiable, Codable, Equatable {
    public let id: Int
    public let name: String
    public let status: String
    public let species: String
    public let type: String
    public let gender: String
    public let origin: RMLocationReference
    public let location: RMLocationReference
    public let image: String
    public let episode: [String]
    public let url: String
    public let created: String
}

public struct RMLocationReference: Codable, Equatable {
    public let name: String
    public let url: String
}
