//
//  FavoritesViewModel.swift
//  MecaLens
//

import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published private(set) var favorites: [CarPart] = []

    private let repository: CarPartRepository
    private let favoritesStore: FavoritesStore
    private var cancellable: AnyCancellable?

    init(repository: CarPartRepository, favoritesStore: FavoritesStore) {
        self.repository = repository
        self.favoritesStore = favoritesStore
        refresh()
        cancellable = favoritesStore.$favorites
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
    }

    func refresh() {
        let ids = favoritesStore.favorites
        favorites = repository.parts
            .filter { ids.contains($0.id) }
            .sorted(by: { $0.name < $1.name })
    }

    func remove(_ part: CarPart) {
        favoritesStore.toggle(id: part.id)
        refresh()
    }
}

