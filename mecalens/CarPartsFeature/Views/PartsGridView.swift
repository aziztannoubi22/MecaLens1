//
//  PartsGridView.swift
//  MecaLens
//

import SwiftUI

struct PartsGridView: View {
    @StateObject private var viewModel: PartsGridViewModel
    @ObservedObject private var favoritesStore: FavoritesStore
    @ObservedObject private var repository: CarPartRepository
    @State private var presentFavorites = false

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 16)]

    init(repository: CarPartRepository = CarPartRepository(),
         favoritesStore: FavoritesStore = FavoritesStore()) {
        _repository = ObservedObject(wrappedValue: repository)
        _favoritesStore = ObservedObject(wrappedValue: favoritesStore)
        _viewModel = StateObject(wrappedValue: PartsGridViewModel(repository: repository, favoritesStore: favoritesStore))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView {
                        Label(error, systemImage: "exclamationmark.triangle")
                    } actions: {
                        Button("retry") {
                            Task { await viewModel.load() }
                        }
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.filtered) { part in
                                NavigationLink(value: part) {
                                    PartCardView(part: part,
                                                 repository: repository,
                                                 favoritesStore: favoritesStore)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                    .overlay {
                        if !viewModel.isLoading && viewModel.filtered.isEmpty {
                            ContentUnavailableView(
                                "Aucun résultat",
                                systemImage: "magnifyingglass",
                                description: Text("Aucune pièce ne correspond à votre recherche")
                            )
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Bibliothèque de pièces")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        presentFavorites.toggle()
                    } label: {
                        Label("Favoris", systemImage: "heart")
                    }
                }
            }
            .navigationDestination(for: CarPart.self) { part in
                PartDetailView(viewModel: PartDetailViewModel(part: part, favoritesStore: favoritesStore), repository: repository)
            }
            .sheet(isPresented: $presentFavorites) {
                FavoritesView(repository: repository, favoritesStore: favoritesStore)
            }
            .task { await viewModel.load() }
            .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Rechercher une pièce...")
        }
    }
}

private struct PartCardView: View {
    let part: CarPart
    let repository: CarPartRepository
    @ObservedObject var favoritesStore: FavoritesStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topLeading) {
                if let imageName = part.primaryImage {
                    CarPartImageView(resource: imageName, repository: repository)
                        .frame(height: 140)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(alignment: .topTrailing) {
                            let favorite = favoritesStore.isFavorite(id: part.id)
                            Image(systemName: favorite ? "heart.fill" : "heart")
                                .padding(8)
                                .foregroundStyle(favorite ? .red : .white)
                                .background(Circle().fill(.ultraThinMaterial).shadow(radius: 2))
                                .padding(6)
                        }
                } else {
                    Color.secondary.opacity(0.1)
                        .frame(height: 140)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                if part.isNew {
                    NewBadgeView()
                        .padding(8)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(part.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(part.category)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(part.tags.prefix(3), id: \.self) { tag in
                            TagView(text: tag)
                        }
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

#Preview("Parts grid") {
    let repository = CarPartRepository()
    repository.inject(parts: CarPart.samples)
    let favorites = FavoritesStore(defaults: .init(suiteName: "Preview") ?? .standard)
    return PartsGridView(repository: repository, favoritesStore: favorites)
}

