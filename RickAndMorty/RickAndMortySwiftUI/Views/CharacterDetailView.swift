import SwiftUI

public struct CharacterDetailView: View {
    @StateObject private var viewModel: CharacterDetailViewModel

    public init(id: Int, service: CharacterServiceProtocol) {
        _viewModel = StateObject(wrappedValue: CharacterDetailViewModel(id: id, service: service))
    }

    public var body: some View {
        Group {

            if case .error(let message) = viewModel.state {
                VStack(spacing: 8) {
                    Text("Failed to load character")
                        .font(.headline)
                    Text(message)
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task { viewModel.onAppear() }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            else if viewModel.character == nil {
                ProgressView("Loading...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            else if let character = viewModel.character {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        AsyncImage(url: URL(string: character.image)) { phase in
                            switch phase {
                            case .empty:
                                ProgressView().frame(height: 200)
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(maxWidth: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            case .failure:
                                Image(systemName: "photo")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(height: 200)
                                    .foregroundColor(.secondary)
                            @unknown default:
                                EmptyView()
                            }
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text(character.name)
                                .font(.largeTitle)
                                .bold()
                            Text("Status: \(character.status)")
                            Text("Species: \(character.species)")
                            Text("Gender: \(character.gender)")
                            Text("Origin: \(character.origin.name)")
                            Text("Location: \(character.location.name)")
                            Text("Episodes: \(character.episode.count)")

                            if !character.episode.isEmpty {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Episode URLs:")
                                        .bold()
                                    ForEach(character.episode.prefix(3), id: \.self) { url in
                                        Text(url)
                                            .font(.footnote)
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Spacer()
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.onAppear()
        }
    }
}

struct CharacterDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            CharacterDetailView(id: 1, service: CharacterService(client: URLSessionNetworkClient()))
        }
    }
}
