import Foundation
import Combine

@MainActor
public final class CharacterListViewModel: ObservableObject {
    
    @Published public private(set) var characters: [Character] = []
    @Published public private(set) var state: ListState = .idle


    @Published public var searchQuery: String = "" {
        didSet { scheduleDebouncedSearch() }
    }

    @Published public var selectedStatus: StatusFilter = .all {
        didSet { Task { await resetAndFetch() } }
    }

    @Published public var selectedCharacterID: Int? = nil


    private let service: CharacterServiceProtocol
    private var currentPage: Int = 1
    private var canLoadMorePages: Bool = true
    private var isLoading: Bool = false
    private var debounceTask: Task<Void, Never>? = nil
    private var suppressSearch: Bool = false


    public init(service: CharacterServiceProtocol) {
        self.service = service
    }

    public func onAppear() {
        if characters.isEmpty {
            Task { await fetch() }
        }
    }

    public func loadMoreIfNeeded(currentItem item: Character) {
        guard canLoadMorePages, !isLoading else { return }
        if item.id == characters.last?.id {
            Task { await fetch() }
        }
    }

    public func selectCharacter(id: Int) {
        cancelPendingSearch()
        print("[CharacterListViewModel] selectCharacter(id: \(id))")
        selectedCharacterID = id
    }

    public func clearSelection() {
        selectedCharacterID = nil
    }


    public func cancelPendingSearch() {
        debounceTask?.cancel()
        debounceTask = nil
        suppressSearch = true

        Task.detached {
            try? await Task.sleep(nanoseconds: 700_000_000)
            await MainActor.run { [weak self] in
                self?.suppressSearch = false
            }
        }
    }

    public func resetAndFetch() async {
        debounceTask?.cancel()
        currentPage = 1
        canLoadMorePages = true
        await fetch()
    }


    private func scheduleDebouncedSearch() {
        // If suppressed (for example during navigation), skip scheduling
        if suppressSearch { return }
        debounceTask?.cancel()
        let query = searchQuery

        debounceTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)

            if Task.isCancelled { return }
            await MainActor.run { [weak self] in
                guard let strongSelf = self else { return }
                if strongSelf.searchQuery == query {
                    Task { await strongSelf.resetAndFetch() }
                }
            }
        }
    }

    private func fetch() async {
        guard !isLoading, canLoadMorePages else { return }
        isLoading = true

        if characters.isEmpty {
            state = .loading
        }

        do {
            let response = try await service.fetchCharacters(
                page: currentPage,
                name: searchQuery.isEmpty ? nil : searchQuery,
                status: selectedStatus
            )

            let newCharacters = response.toDomain()
            if currentPage == 1 {
                if newCharacters.isEmpty {
                    characters = []
                    state = .empty
                } else {
                    characters = newCharacters
                    state = .loaded
                }
            } else {
                characters.append(contentsOf: newCharacters)
                state = .loaded
            }

            if let next = response.info.next, !next.isEmpty {
                canLoadMorePages = true
                currentPage += 1
            } else {
                canLoadMorePages = false
            }

        } catch {
            state = .error(error.localizedDescription)
        }

        isLoading = false
    }
}
