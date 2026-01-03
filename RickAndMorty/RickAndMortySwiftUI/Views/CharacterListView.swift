 import SwiftUI

public struct CharacterListView: View {
    @StateObject private var viewModel: CharacterListViewModel
    private let service: CharacterServiceProtocol

    @State private var selectedCharacterID: Int? = nil

    public init(viewModel: CharacterListViewModel, service: CharacterServiceProtocol) {
        self._viewModel = StateObject(wrappedValue: viewModel)
        self.service = service
    }

    public var body: some View {
        NavigationView {
            VStack(spacing: 8) {
                SearchBarView(text: $viewModel.searchQuery)
                StatusFilterPicker(selectedStatus: $viewModel.selectedStatus)
                content
            }
            .navigationTitle("Characters")
        }
        .onAppear {
            viewModel.onAppear()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            VStack(spacing: 8) {
                Text("An error occurred")
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    Task { await viewModel.resetAndFetch() }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .empty:
            Text("No characters found")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded:
            listView
        }
    }

    private var listView: some View {
        ScrollView {
            LazyVStack(alignment: .leading) {
                ForEach(viewModel.characters) { character in
           
                    NavigationLink(
                        tag: character.id,
                        selection: $selectedCharacterID
                    ) {
                        CharacterDetailView(id: character.id, service: service)
                    } label: {
                        CharacterRowView(character: character)
                            .onAppear {
                                viewModel.loadMoreIfNeeded(currentItem: character)
                            }
                            .onTapGesture {
                                viewModel.selectCharacter(id: character.id)
                                selectedCharacterID = character.id
                            }
                    }
                    .buttonStyle(PlainButtonStyle())
                    Divider()
                }

                if viewModel.state == .loading {
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding()
                        Spacer()
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }
}

#if DEBUG
struct CharacterListView_Previews: PreviewProvider {
    static var previews: some View {
        let service = CharacterService(client: URLSessionNetworkClient())
        CharacterListView(viewModel: CharacterListViewModel(service: service), service: service)
    }
}
#endif
