//
//  FilteredPartsView.swift
//  mecaLens1
//
//  Vue pour afficher les pièces filtrées par nom/catégorie
//  Cette vue redirige vers la bibliothèque avec le filtre pré-rempli
//

import SwiftUI

struct FilteredPartsView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    let partName: String
    let partCategory: String?
    @Binding var selectedTab: DashboardView.TabItem
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(theme.primaryColor)
                
                Text("Redirection vers la bibliothèque")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                Text("Recherche: \(partName)")
                    .font(.system(size: 16))
                    .foregroundColor(theme.textSecondary)
                
                Button {
                    selectedTab = .biblio
                    dismiss()
                } label: {
                    Text("Ouvrir la bibliothèque")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(theme.accentGradient)
                        .cornerRadius(15)
                }
                .padding(.horizontal, 40)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(theme.textPrimary)
                }
            }
        }
    }
}
