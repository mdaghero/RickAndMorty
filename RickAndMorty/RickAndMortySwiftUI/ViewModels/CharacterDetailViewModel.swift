import Foundation
import Combine

@MainActor
public final class CharacterDetailViewModel: ObservableObject {
    @Published public private(set) var character: Character? = nil
    @Published public private(set) var state: DetailState = .idle

    private let service: CharacterServiceProtocol
    private let id: Int
    private var hasLoaded: Bool = false

    public init(id: Int, service: CharacterServiceProtocol) {
        self.id = id
        self.service = service
    }


    public func onAppear() {
        guard !hasLoaded else { return }
        hasLoaded = true
        Task { await fetch() }
    }

    private func fetch() async {
        state = .loading
        do {
            let character = try await service.fetchCharacter(id: id)
            self.character = character
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
