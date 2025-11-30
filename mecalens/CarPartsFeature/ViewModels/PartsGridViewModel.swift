//
//  PartsGridViewModel.swift
//  MecaLens
//

import Foundation
import Combine

@MainActor
final class PartsGridViewModel: ObservableObject {
    @Published private(set) var parts: [CarPart] = []
    @Published var filtered: [CarPart] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = "" {
        didSet { applyFilters() }
    }

    private let repository: CarPartRepository
    private let favoritesStore: FavoritesStore
    private var cancellables = Set<AnyCancellable>()

    init(repository: CarPartRepository, favoritesStore: FavoritesStore) {
        self.repository = repository
        self.favoritesStore = favoritesStore
        repository.$parts
            .receive(on: DispatchQueue.main)
            .sink { [weak self] parts in
                guard let self else { return }
                self.parts = parts.sorted(by: { $0.name < $1.name })
                self.applyFilters()
            }
            .store(in: &cancellables)
    }

    func load() async {
        guard parts.isEmpty else {
            filtered = parts
            return
        }

        isLoading = true
        do {
            try await repository.loadParts()
            parts = repository.parts.sorted(by: { $0.name < $1.name })
            filtered = parts
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func isFavorite(_ part: CarPart) -> Bool {
        favoritesStore.isFavorite(id: part.id)
    }

    private func applyFilters() {
        guard !searchText.isEmpty else {
            filtered = parts
            return
        }

        let needle = searchText.lowercased()
        filtered = parts.filter { part in
            part.name.lowercased().contains(needle) ||
            part.category.lowercased().contains(needle) ||
            part.shortDescription.lowercased().contains(needle) ||
            part.longDescription.lowercased().contains(needle) ||
            part.tags.contains(where: { $0.lowercased().contains(needle) })
        }
    }
}

