import Foundation

public struct CharacterResponse: Codable, Equatable {
    public let id: Int
    public let name: String
    public let status: String
    public let species: String
    public let type: String
    public let gender: String
    public let origin: RMLocationReferenceResponse
    public let location: RMLocationReferenceResponse
    public let image: String
    public let episode: [String]
    public let url: String
    public let created: String
}

extension CharacterResponse {

    public func toDomain() -> Character {
        return Character(
            id: id,
            name: name,
            status: status,
            species: species,
            type: type,
            gender: gender,
            origin: origin.toDomain(),
            location: location.toDomain(),
            image: image,
            episode: episode,
            url: url,
            created: created
        )
    }
}
