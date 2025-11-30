//
//  BibliothequeView.swift
//  mecaLens1
//
//  Bibliothèque complète avec catégories, pièces, photos et fiches
//

import SwiftUI

struct BibliothequeView: View {
    @EnvironmentObject var theme: ThemeManager
    @Binding var selectedTab: DashboardView.TabItem
    @StateObject private var libraryService = LibraryService()
    @StateObject private var aiService = AIRecommendationService()
    @State private var searchText = ""
    @State private var selectedCategory: LibraryCategory?
    @State private var selectedPart: LibraryPart?
    @State private var showPartDetail = false
    @State private var showEducationalSheet = false
    
    private var filteredCategories: [LibraryCategory] {
        if searchText.isEmpty {
            return libraryService.categories
        }
        
        return libraryService.categories.filter { category in
            category.name.localizedCaseInsensitiveContains(searchText) ||
            category.parts.contains { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    private var filteredParts: [LibraryPart] {
        guard let category = selectedCategory else { return [] }
        
        if searchText.isEmpty {
            return category.parts
        }
        
        return category.parts.filter { part in
            part.name.localizedCaseInsensitiveContains(searchText) ||
            part.shortDescription.localizedCaseInsensitiveContains(searchText) ||
            part.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
        }
    }
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Barre de recherche et filtre
                searchAndFilterView
                
                // Contenu principal
                if libraryService.isLoading {
                    loadingView
                } else if let error = libraryService.errorMessage {
                    errorView(error)
                } else if selectedCategory == nil {
                    categoriesView
                } else {
                    partsGridView
                }
            }
        }
        .task {
            await libraryService.loadLibrary()
        }
        .sheet(isPresented: $showPartDetail) {
            if let part = selectedPart {
                PartDetailSheetView(part: part, libraryService: libraryService)
                    .environmentObject(theme)
            }
        }
        .sheet(isPresented: $showEducationalSheet) {
            if let part = selectedPart {
                AIEducationalSheetView(part: Part(name: part.name, icon: iconForPart(part.name), date: "", category: part.category))
                    .environmentObject(theme)
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            if selectedCategory != nil {
                Button {
                    withAnimation {
                        selectedCategory = nil
                        searchText = ""
                    }
                } label: {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(theme.textPrimary)
                        .shadow(color: theme.shadowColor, radius: 3)
                }
            } else {
                Button {
                    withAnimation {
                        selectedTab = .home
                    }
                } label: {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(theme.textPrimary)
                        .shadow(color: theme.shadowColor, radius: 3)
                }
            }
            
            Spacer()
            
            Text(selectedCategory?.name ?? "Bibliothèque")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(theme.textPrimary)
                .shadow(color: theme.shadowColor, radius: 2)
            
            Spacer()
            
            Image(systemName: "arrow.left.circle.fill")
                .font(.system(size: 28))
                .foregroundColor(.clear)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 10)
    }
    
    // MARK: - Search and Filter
    private var searchAndFilterView: some View {
        VStack(spacing: 12) {
            // Barre de recherche
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(theme.textSecondary)
                    .padding(.leading, 16)
                
                TextField("Rechercher une pièce...", text: $searchText)
                    .foregroundColor(theme.textPrimary)
                    .font(.system(size: 16))
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.trailing, 12)
                }
            }
            .frame(height: 50)
            .background(theme.surfaceColor)
            .cornerRadius(15)
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
            
            // Filtres par catégorie (si on est dans les catégories)
            if selectedCategory == nil && !libraryService.categories.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(libraryService.categories) { category in
                            CategoryFilterButton(
                                category: category,
                                isSelected: false,
                                action: {
                                    withAnimation {
                                        selectedCategory = category
                                        searchText = ""
                                    }
                                }
                            )
                            .environmentObject(theme)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 15)
    }
    
    // MARK: - Categories View
    private var categoriesView: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 15),
                GridItem(.flexible(), spacing: 15)
            ], spacing: 15) {
                ForEach(filteredCategories) { category in
                    CategoryCard(category: category) {
                        withAnimation {
                            selectedCategory = category
                        }
                    }
                    .environmentObject(theme)
                }
            }
            .padding(20)
            .padding(.bottom, 100)
        }
    }
    
    // MARK: - Parts Grid View
    private var partsGridView: some View {
        ScrollView {
            if filteredParts.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundColor(theme.textSecondary)
                    Text("Aucune pièce trouvée")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 100)
            } else {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 160), spacing: 16)
                ], spacing: 16) {
                    ForEach(filteredParts) { part in
                        PartCard(part: part, libraryService: libraryService) {
                            selectedPart = part
                            showPartDetail = true
                        } onEducationalTap: {
                            selectedPart = part
                            showEducationalSheet = true
                        }
                        .environmentObject(theme)
                    }
                }
                .padding(20)
                .padding(.bottom, 100)
            }
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: theme.textPrimary))
                .scaleEffect(1.5)
            Text("Chargement de la bibliothèque...")
                .font(.system(size: 16))
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(theme.warningColor)
            Text(error)
                .font(.system(size: 16))
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("Réessayer") {
                Task {
                    await libraryService.loadLibrary()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(theme.accentGradient)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func iconForPart(_ name: String) -> String {
        let lower = name.lowercased()
        if lower.contains("alternateur") { return "bolt.circle.fill" }
        if lower.contains("radiateur") { return "thermometer" }
        if lower.contains("batterie") { return "battery.100.bolt" }
        if lower.contains("turbo") { return "wind" }
        if lower.contains("démarreur") { return "power" }
        return "wrench.and.screwdriver.fill"
    }
}

// MARK: - Category Card
struct CategoryCard: View {
    @EnvironmentObject var theme: ThemeManager
    let category: LibraryCategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(theme.accentGradient)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: category.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                }
                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 3)
                
                Text(category.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                HStack(spacing: 4) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 10))
                    Text("\(category.partsCount) pièces")
                        .font(.system(size: 12))
                }
                .foregroundColor(theme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .padding(.horizontal, 12)
            .background(theme.cardColor)
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Category Filter Button
struct CategoryFilterButton: View {
    @EnvironmentObject var theme: ThemeManager
    let category: LibraryCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12))
                Text(category.name)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? theme.accentGradient : theme.cardColor)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
        }
    }
}

// MARK: - Part Card
struct PartCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: LibraryPart
    let libraryService: LibraryService
    let onTap: () -> Void
    let onEducationalTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Image
            ZStack(alignment: .topTrailing) {
                if let imagePath = part.primaryImage,
                   let imageURL = libraryService.getImageURL(for: imagePath) {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure, .empty:
                            placeholderImage
                        @unknown default:
                            placeholderImage
                        }
                    }
                    .frame(height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    placeholderImage
                }
                
                // Bouton fiche éducative IA
                Button(action: onEducationalTap) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Circle().fill(theme.warningColor))
                }
                .padding(8)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(part.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(2)
                
                Text(part.category)
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
                
                if !part.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(part.tags.prefix(2), id: \.self) { tag in
                                Text(tag)
                                    .font(.system(size: 10))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(theme.primaryColor.opacity(0.2))
                                    .foregroundColor(theme.primaryColor)
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(theme.cardColor)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(theme.borderColor, lineWidth: 1)
        )
        .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        .onTapGesture {
            onTap()
        }
    }
    
    private var placeholderImage: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(theme.surfaceColor)
            .frame(height: 140)
            .overlay {
                Image(systemName: "photo")
                    .font(.system(size: 40))
                    .foregroundColor(theme.textSecondary)
            }
    }
}

// MARK: - Part Detail Sheet
struct PartDetailSheetView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    let part: LibraryPart
    let libraryService: LibraryService
    @State private var currentImageIndex = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Carousel d'images
                        if !part.images.isEmpty {
                            TabView(selection: $currentImageIndex) {
                                ForEach(Array(part.images.enumerated()), id: \.offset) { index, imagePath in
                                    if let imageURL = libraryService.getImageURL(for: imagePath) {
                                        AsyncImage(url: imageURL) { phase in
                                            switch phase {
                                            case .success(let image):
                                                image
                                                    .resizable()
                                                    .scaledToFill()
                                            case .failure, .empty:
                                                placeholderImage
                                            @unknown default:
                                                placeholderImage
                                            }
                                        }
                                        .frame(height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .tag(index)
                                    }
                                }
                            }
                            .frame(height: 320)
                            .tabViewStyle(.page(indexDisplayMode: .never))
                            
                            // Indicateurs de page
                            if part.images.count > 1 {
                                HStack(spacing: 6) {
                                    ForEach(0..<part.images.count, id: \.self) { index in
                                        Circle()
                                            .fill(index == currentImageIndex ? Color.white : Color.white.opacity(0.4))
                                            .frame(width: 8, height: 8)
                                    }
                                }
                                .padding(.top, -30)
                            }
                        }
                        
                        // Titre et catégorie
                        VStack(alignment: .leading, spacing: 6) {
                            Text(part.name)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text(part.category)
                                .font(.system(size: 16))
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.horizontal, 20)
                        
                        // Description courte
                        Text(part.shortDescription)
                            .font(.system(size: 16))
                            .foregroundColor(theme.textPrimary)
                            .padding(.horizontal, 20)
                        
                        // Tags
                        if !part.tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(part.tags, id: \.self) { tag in
                                        Text(tag)
                                            .font(.system(size: 12))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(theme.primaryColor.opacity(0.2))
                                            .foregroundColor(theme.primaryColor)
                                            .cornerRadius(8)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        
                        // Description détaillée
                        if !part.longDescription.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Fiche Technique")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(theme.textPrimary)
                                
                                Text(part.longDescription)
                                    .font(.system(size: 15))
                                    .foregroundColor(theme.textSecondary)
                                    .lineSpacing(4)
                            }
                            .padding(20)
                            .background(theme.cardColor)
                            .cornerRadius(16)
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.vertical, 10)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
        }
    }
    
    private var placeholderImage: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(theme.surfaceColor)
            .frame(height: 300)
            .overlay {
                Image(systemName: "photo")
                    .font(.system(size: 50))
                    .foregroundColor(theme.textSecondary)
            }
    }
}
