import XCTest
@testable import RickAndMorty

final class CharacterListViewModelTests: XCTestCase {
    func testSearchResetsPaginationAndResults() async throws {
        // Arrange
        let service = MockCharacterService()
        var callCount = 0
        var capturedPages: [Int] = []
        service.fetchCharactersHandler = { page, name, status in
            callCount += 1
            capturedPages.append(page)
            // Return different characters based on call count
            let info = InfoResponse(count: 1, pages: 1, next: nil, prev: nil)
            if callCount == 1 {
                let char = CharacterResponse(
                    id: 1,
                    name: "Rick",
                    status: "Alive",
                    species: "Human",
                    type: "",
                    gender: "Male",
                    origin: RMLocationReferenceResponse(name: "Earth", url: ""),
                    location: RMLocationReferenceResponse(name: "Earth", url: ""),
                    image: "",
                    episode: [],
                    url: "",
                    created: ""
                )
                return CharacterListResponse(info: info, results: [char])
            } else {
                let char = CharacterResponse(
                    id: 2,
                    name: "Morty",
                    status: "Alive",
                    species: "Human",
                    type: "",
                    gender: "Male",
                    origin: RMLocationReferenceResponse(name: "Earth", url: ""),
                    location: RMLocationReferenceResponse(name: "Earth", url: ""),
                    image: "",
                    episode: [],
                    url: "",
                    created: ""
                )
                return CharacterListResponse(info: info, results: [char])
            }
        }
        let viewModel = await CharacterListViewModel(service: service)

        // Act: perform initial fetch
        await viewModel.resetAndFetch()
        // Assert initial state
        let firstName = await MainActor.run {
            viewModel.characters.first?.name
        }
        // Comprobar en la aserción normal
        XCTAssertEqual(firstName, "Rick")
        XCTAssertEqual(capturedPages.last, 1)

        // Act: update search query which should reset page to 1
        await MainActor.run {
            viewModel.searchQuery = "Morty"
        }
        // Esperar el debounce
        try await Task.sleep(nanoseconds: 400_000_000)

        // Assert that page restarted at 1 and results were replaced
        let updatedFirstName = await MainActor.run {
            viewModel.characters.first?.name
        }
        XCTAssertEqual(updatedFirstName, "Morty")
        XCTAssertEqual(capturedPages.last, 1)
        XCTAssertEqual(callCount, 2)
    }

    func testStatusFilterReset() async throws {
        let service = MockCharacterService()
        var callArgs: [(Int, StatusFilter)] = []
        service.fetchCharactersHandler = { page, name, status in
            callArgs.append((page, status))
            let info: InfoResponse
            if status == .all {
                info = InfoResponse(count: 2, pages: 2, next: page == 1 ? "next" : nil, prev: nil)
            } else {
                info = InfoResponse(count: 1, pages: 1, next: nil, prev: nil)
            }
            // Always return one dummy character (DTO)
            let char = CharacterResponse(
                id: page,
                name: "Char\(page)",
                status: status == .alive ? "Alive" : "Unknown",
                species: "Human",
                type: "",
                gender: "Male",
                origin: RMLocationReferenceResponse(name: "Earth", url: ""),
                location: RMLocationReferenceResponse(name: "Earth", url: ""),
                image: "",
                episode: [],
                url: "",
                created: ""
            )
            return CharacterListResponse(info: info, results: [char])
        }
        let viewModel = await CharacterListViewModel(service: service)

        // Act: load first page with `.all` status
        await viewModel.resetAndFetch()
        // The service should have been called once with page=1, status=.all
        XCTAssertEqual(callArgs.last?.0, 1)
        XCTAssertEqual(callArgs.last?.1, .all)
        // Now load more to page 2
        if let firstChar = await viewModel.characters.first {
            await viewModel.loadMoreIfNeeded(currentItem: firstChar)
        }
        // Wait a moment for async call to complete
        try await Task.sleep(nanoseconds: 200_000_000)
        // Should have requested page 2 with status `.all`
        XCTAssertEqual(callArgs.last?.0, 2)
        XCTAssertEqual(callArgs.last?.1, .all)

        // Act: change the status filter to `.alive` which should reset to page 1
        await MainActor.run {
            viewModel.selectedStatus = .alive
        }
        // Wait for fetch
        try await Task.sleep(nanoseconds: 200_000_000)
        // Assert that the last call used page=1 and status `.alive`
        XCTAssertEqual(callArgs.last?.0, 1)
        XCTAssertEqual(callArgs.last?.1, .alive)
    }
}
