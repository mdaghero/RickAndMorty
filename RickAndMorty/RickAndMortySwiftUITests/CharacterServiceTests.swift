import XCTest
@testable import RickAndMorty


final class CharacterServiceTests: XCTestCase {
    @MainActor
    func testFetchCharactersSuccess() async throws {
 
        let json = """
        {
          "info": {
            "count": 1,
            "pages": 1,
            "next": null,
            "prev": null
          },
          "results": [
            {
              "id": 1,
              "name": "Rick Sanchez",
              "status": "Alive",
              "species": "Human",
              "type": "",
              "gender": "Male",
              "origin": { "name": "Earth", "url": "" },
              "location": { "name": "Earth", "url": "" },
              "image": "",
              "episode": [],
              "url": "",
              "created": ""
            }
          ]
        }
        """
        let mock = MockNetworkClient()
        mock.data = json.data(using: .utf8)
        let service = CharacterService(client: mock)

        // Act
        let response = try await service.fetchCharacters(page: 1, name: nil, status: .all)

        // Assert
        XCTAssertEqual(response.results.count, 1)
        XCTAssertEqual(response.results.first?.name, "Rick Sanchez")
    }

    @MainActor
    func testFetchCharactersDecodeError() async {
     
        let invalidJSON = "{ \"invalid\": 42 }"
        let mock = MockNetworkClient()
        mock.data = invalidJSON.data(using: .utf8)
        let service = CharacterService(client: mock)

        // Act & Assert
        do {
            _ = try await service.fetchCharacters(page: 1, name: nil, status: .all)
            XCTFail("Expected decoding to throw an error")
        } catch {
            // Success: an error was thrown
        }
    }

    @MainActor
    func testFetchCharacterFailurePropagatesError() async {
        // Arrange a mock that always throws
        let mock = MockNetworkClient()
        mock.error = NetworkError.invalidStatusCode(404)
        let service = CharacterService(client: mock)

        // Act & Assert
        do {
            _ = try await service.fetchCharacter(id: 99)
            XCTFail("Expected network error to be thrown")
        } catch let error as NetworkError {
            XCTAssertEqual(error, NetworkError.invalidStatusCode(404))
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
}
