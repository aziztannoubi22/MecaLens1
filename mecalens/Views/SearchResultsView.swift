//
//  SearchResultsView.swift
//  mecaLens1
//
//  Vue pour afficher les résultats de recherche globale
//

import SwiftUI

struct SearchResultsView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject var searchService: GlobalSearchService
    @Environment(\.dismiss) var dismiss
    
    let onResultTap: (SearchResult) -> Void
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.textPrimary)
                            .shadow(color: theme.shadowColor, radius: 3)
                    }
                    
                    Spacer()
                    
                    Text("Résultats de recherche")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .shadow(color: theme.shadowColor, radius: 2)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 15)
                .background(theme.surfaceColor.opacity(0.3))
                
                // Résultats
                if searchService.isSearching {
                    VStack(spacing: 20) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: theme.textPrimary))
                            .scaleEffect(1.5)
                        Text("Recherche en cours...")
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchService.searchResults.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(theme.textSecondary)
                        Text("Aucun résultat trouvé")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(theme.textPrimary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(searchService.searchResults) { result in
                                SearchResultRow(result: result) {
                                    onResultTap(result)
                                }
                                .environmentObject(theme)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 15)
                    }
                }
            }
        }
    }
}

// MARK: - Search Result Row
struct SearchResultRow: View {
    @EnvironmentObject var theme: ThemeManager
    let result: SearchResult
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 15) {
                // Icon
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: result.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(result.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .multilineTextAlignment(.leading)
                    
                    if let subtitle = result.subtitle {
                        Text(subtitle)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(1)
                    }
                    
                    HStack(spacing: 8) {
                        // Type badge
                        Text(typeLabel)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(typeColor)
                            .cornerRadius(8)
                        
                        if let category = result.category {
                            Text(category)
                                .font(.system(size: 12))
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(15)
            .background(theme.cardColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var iconColor: Color {
        switch result.type {
        case .quiz:
            return theme.primaryColor
        case .carPart:
            return theme.warningColor
        case .part:
            return theme.successColor
        case .category:
            return theme.textSecondary
        }
    }
    
    private var typeLabel: String {
        switch result.type {
        case .quiz:
            return "Quiz"
        case .carPart:
            return "Bibliothèque"
        case .part:
            return "Pièce"
        case .category:
            return "Catégorie"
        }
    }
    
    private var typeColor: Color {
        switch result.type {
        case .quiz:
            return theme.primaryColor
        case .carPart:
            return theme.warningColor
        case .part:
            return theme.successColor
        case .category:
            return theme.textSecondary
        }
    }
}

