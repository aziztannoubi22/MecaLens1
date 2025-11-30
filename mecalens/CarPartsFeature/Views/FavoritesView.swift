//
//  FavoritesView.swift
//  MecaLens
//

import SwiftUI

struct FavoritesView: View {
    @StateObject private var viewModel: FavoritesViewModel
    let repository: CarPartRepository
    @ObservedObject private var favoritesStore: FavoritesStore

    init(repository: CarPartRepository, favoritesStore: FavoritesStore) {
        self.repository = repository
        self._favoritesStore = ObservedObject(wrappedValue: favoritesStore)
        _viewModel = StateObject(wrappedValue: FavoritesViewModel(repository: repository, favoritesStore: favoritesStore))
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.favorites) { part in
                    NavigationLink {
                        PartDetailView(viewModel: PartDetailViewModel(part: part, favoritesStore: favoritesStore), repository: repository)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(part.name)
                            Text(part.category)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("favorites")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("close") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.refresh()
            }
        }
    }

    @Environment(\.dismiss) private var dismiss

    private func delete(at offsets: IndexSet) {
        offsets.map { viewModel.favorites[$0] }.forEach(viewModel.remove)
    }
}

#Preview("Favorites list") {
    let repository = CarPartRepository()
    repository.inject(parts: CarPart.samples)
    let store = FavoritesStore(defaults: UserDefaults(suiteName: "FavoritesPreview") ?? .standard)
    store.toggle(id: CarPart.sample.id)
    return FavoritesView(repository: repository, favoritesStore: store)
}

