//
//  PartDetailView.swift
//  MecaLens
//

import SwiftUI

struct PartDetailView: View {
    @ObservedObject var viewModel: PartDetailViewModel
    let repository: CarPartRepository
    @EnvironmentObject var theme: ThemeManager
    @State private var showShareSheet = false
    @State private var currentImageIndex = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Image Carousel avec swipe
                imageCarousel
                
                // Header avec favoris
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(viewModel.part.name)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(viewModel.part.category)
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                    }
                    
                    Spacer()
                    
                    // Bouton Favoris
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.toggleFavorite()
                        }
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 28))
                            .foregroundColor(viewModel.isFavorite ? .red : theme.textSecondary)
                            .scaleEffect(viewModel.isFavorite ? 1.2 : 1.0)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if viewModel.part.isNew {
                        NewBadgeView()
                    }
                }
                .padding(.horizontal, 20)
                
                // Description courte
                Text(viewModel.part.shortDescription)
                    .font(.system(size: 16))
                    .foregroundColor(theme.textPrimary)
                    .padding(.horizontal, 20)
                
                // Tags
                if !viewModel.part.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(viewModel.part.tags, id: \.self) { tag in
                                TagView(text: tag)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                
                // Fiche éducative
                educationalCard
                
                // Description détaillée
                if !viewModel.part.longDescription.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Informations détaillées")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        
                        Text(viewModel.part.longDescription)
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
        .background(theme.primaryGradient.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showShareSheet.toggle()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(theme.textPrimary)
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [viewModel.part.name, viewModel.part.shortDescription])
        }
    }

    private var imageCarousel: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $currentImageIndex) {
                ForEach(Array(viewModel.part.images.enumerated()), id: \.offset) { index, imageName in
                    CarPartImageView(resource: imageName, repository: repository)
                        .frame(height: 350)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal, 4)
                        .tag(index)
                }
            }
            .frame(height: 380)
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentImageIndex)
            
            // Indicateur de page personnalisé
            if viewModel.part.images.count > 1 {
                HStack(spacing: 6) {
                    ForEach(0..<viewModel.part.images.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentImageIndex ? Color.white : Color.white.opacity(0.4))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 15)
            }
        }
    }
    
    private var educationalCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "book.fill")
                    .font(.system(size: 24))
                    .foregroundColor(theme.primaryColor)
                
                Text("Fiche Éducative")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            
            Divider()
                .background(theme.borderColor)
            
            // Spécifications
            if let specs = parseSpecs(from: viewModel.part.longDescription) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Spécifications techniques")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    ForEach(specs, id: \.self) { spec in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(theme.successColor)
                            
                            Text(spec)
                                .font(.system(size: 15))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
            
            // Entretien
            if let maintenance = parseMaintenance(from: viewModel.part.longDescription) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Entretien")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "wrench.and.screwdriver.fill")
                            .font(.system(size: 14))
                            .foregroundColor(theme.warningColor)
                        
                        Text(maintenance)
                            .font(.system(size: 15))
                            .foregroundColor(theme.textSecondary)
                            .lineSpacing(4)
                    }
                }
            }
        }
        .padding(20)
        .background(theme.cardColor)
        .cornerRadius(16)
        .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
    
    private func parseSpecs(from text: String) -> [String]? {
        guard let specsRange = text.range(of: "**Spécifications techniques:**") else {
            return nil
        }
        
        let afterSpecs = String(text[specsRange.upperBound...])
        guard let maintenanceRange = afterSpecs.range(of: "**Entretien:**") else {
            return nil
        }
        
        let specsText = String(afterSpecs[..<maintenanceRange.lowerBound])
        let specs = specsText.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && $0.hasPrefix("•") }
            .map { $0.replacingOccurrences(of: "•", with: "").trimmingCharacters(in: .whitespaces) }
        
        return specs.isEmpty ? nil : specs
    }
    
    private func parseMaintenance(from text: String) -> String? {
        guard let maintenanceRange = text.range(of: "**Entretien:**") else {
            return nil
        }
        
        let maintenance = String(text[maintenanceRange.upperBound...])
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        return maintenance.isEmpty ? nil : maintenance
    }
}

#Preview("Part detail") {
    let sample = CarPart.sample
    let repository = CarPartRepository()
    repository.inject(parts: CarPart.samples)
    return PartDetailView(viewModel: PartDetailViewModel(part: sample, favoritesStore: FavoritesStore()), repository: repository)
}

