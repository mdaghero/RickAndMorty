import Foundation

public struct CharacterListResponse: Codable, Equatable {
    public let info: InfoResponse
    public let results: [CharacterResponse]
}

extension CharacterListResponse {
    public func toDomain() -> [Character] {
        return results.map { $0.toDomain() }
    }
}
