import Foundation

/// Abstraction over the Rick and Morty REST API.  The service hides URL
/// construction and decoding, and exposes high level methods for fetching
/// characters and individual details.
///
///
public protocol CharacterServiceProtocol {
    /// Fetches a paginated list of characters.  Optional `name` and
    /// `status` parameters are added as query parameters when present.
    func fetchCharacters(page: Int, name: String?, status: StatusFilter) async throws -> CharacterListResponse
    /// Fetches a single character by id.
    func fetchCharacter(id: Int) async throws -> Character
}

public final class CharacterService: CharacterServiceProtocol {
    private let client: NetworkClient
    private let baseURL: URL

    public init(client: NetworkClient, baseURL: URL = URL(string: "https://rickandmortyapi.com/api")!) {
        self.client = client
        self.baseURL = baseURL
    }

    public func fetchCharacters(page: Int, name: String?, status: StatusFilter) async throws -> CharacterListResponse {
        guard let url = buildCharactersURL(page: page, name: name, status: status) else {
            throw NetworkError.invalidURL
        }
        let data = try await client.getData(from: url)
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(CharacterListResponse.self, from: data)
        } catch {
            throw error
        }
    }

    public func fetchCharacter(id: Int) async throws -> Character {
        let endpoint = baseURL.appendingPathComponent("character/").appendingPathComponent(String(id))
        let data = try await client.getData(from: endpoint)
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(Character.self, from: data)
        } catch {
            throw error
        }
    }

    private func buildCharactersURL(page: Int, name: String?, status: StatusFilter) -> URL? {
        var components = URLComponents(url: baseURL.appendingPathComponent("character"), resolvingAgainstBaseURL: false)
        var queryItems: [URLQueryItem] = [URLQueryItem(name: "page", value: String(page))]
        if let name = name, !name.isEmpty {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }
        if let statusValue = status.queryValue {
            queryItems.append(URLQueryItem(name: "status", value: statusValue))
        }
        components?.queryItems = queryItems
        return components?.url
    }
}
