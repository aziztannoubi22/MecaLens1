//
//  AllPartsView.swift
//  mecaLens1
//
//  View to display all recently studied parts
//

import SwiftUI

struct AllPartsView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    let allParts: [Part] = recentParts + recommendedParts
    
    var filteredParts: [Part] {
        if searchText.isEmpty {
            return allParts
        } else {
            return allParts.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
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
                    
                    Text("Toutes les pièces")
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
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(theme.textSecondary)
                        .padding(.leading, 12)
                    
                    TextField("Rechercher une pièce...", text: $searchText)
                        .foregroundColor(theme.textPrimary)
                        .font(.system(size: 15))
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.trailing, 8)
                    }
                }
                .frame(height: 44)
                .background(theme.surfaceColor)
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .padding(.vertical, 15)
                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                
                // Parts List
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 15),
                        GridItem(.flexible(), spacing: 15)
                    ], spacing: 15) {
                        ForEach(filteredParts, id: \.id) { part in
                            AllPartCard(part: part)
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

// MARK: - All Part Card
struct AllPartCard: View {
    @EnvironmentObject var theme: ThemeManager
    let part: Part
    
    var body: some View {
        Button {
            // Action pour voir les détails de la pièce
            print("Part tapped: \(part.name)")
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(theme.accentGradient.opacity(0.3))
                        .frame(height: 100)
                    
                    Image(systemName: part.icon)
                        .font(.system(size: 40))
                        .foregroundColor(theme.primaryColor)
                }
                
                // Name
                Text(part.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Date (if available)
                if !part.date.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 10))
                            .foregroundColor(theme.textSecondary)
                        Text(part.date)
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(15)
            .background(theme.cardColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

