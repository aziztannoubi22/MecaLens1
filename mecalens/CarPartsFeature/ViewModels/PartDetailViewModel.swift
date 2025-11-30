//
//  PartDetailViewModel.swift
//  MecaLens
//

import Foundation

@MainActor
final class PartDetailViewModel: ObservableObject {
    @Published var part: CarPart
    @Published var isFavorite: Bool
    @Published var showShareSheet = false

    private let favoritesStore: FavoritesStore

    init(part: CarPart, favoritesStore: FavoritesStore) {
        self.part = part
        self.favoritesStore = favoritesStore
        self.isFavorite = favoritesStore.isFavorite(id: part.id)
    }

    func toggleFavorite() {
        favoritesStore.toggle(id: part.id)
        isFavorite = favoritesStore.isFavorite(id: part.id)
    }
}

