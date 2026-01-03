import Foundation
import RickAndMorty

final class MockCharacterService: CharacterServiceProtocol {
    var fetchCharactersHandler: ((Int, String?, StatusFilter) async throws -> CharacterListResponse)?
    var fetchCharacterHandler: ((Int) async throws -> Character)?

    func fetchCharacters(page: Int, name: String?, status: StatusFilter) async throws -> CharacterListResponse {
        if let handler = fetchCharactersHandler {
            return try await handler(page, name, status)
        }
        fatalError("fetchCharactersHandler not implemented")
    }

    func fetchCharacter(id: Int) async throws -> Character {
        if let handler = fetchCharacterHandler {
            return try await handler(id)
        }
        fatalError("fetchCharacterHandler not implemented")
    }
}
