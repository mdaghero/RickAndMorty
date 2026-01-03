//
//  RickAndMortyApp.swift
//  RickAndMorty
//
//  Created by Marcelo Daghero on 2/1/26.
//

import SwiftUI

@main
struct RickAndMortySwiftUIApp: App {
    private let characterService: CharacterServiceProtocol

    init() {
        let networkClient = URLSessionNetworkClient()
        self.characterService = CharacterService(client: networkClient)
    }

    var body: some Scene {
        WindowGroup {
            CharacterListView(viewModel: CharacterListViewModel(service: characterService), service: characterService)
        }
    }
}
