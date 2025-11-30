//
//  AIEducationalSheetView.swift
//  mecaLens1
//
//  Vue pour afficher les fiches éducatives générées par IA
//

import SwiftUI

struct AIEducationalSheetView: View {
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.dismiss) var dismiss
    let part: Part
    @StateObject private var aiService = AIRecommendationService()
    @State private var educationalSheet: EducationalSheet?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.primaryGradient
                    .ignoresSafeArea()
                
                if isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: theme.textPrimary))
                            .scaleEffect(1.5)
                        Text("Génération de la fiche éducative...")
                            .font(.system(size: 16))
                            .foregroundColor(theme.textSecondary)
                    }
                } else if let error = errorMessage {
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
                                await loadEducationalSheet()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(theme.accentGradient)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                } else if let sheet = educationalSheet {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 25) {
                            // Header
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 24))
                                        .foregroundColor(theme.warningColor)
                                    
                                    Text("Fiche Éducative IA")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(theme.textSecondary)
                                }
                                
                                Text(sheet.title)
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(theme.textPrimary)
                                
                                Text("Généré par \(sheet.aiModel)")
                                    .font(.system(size: 12))
                                    .foregroundColor(theme.textSecondary)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                            
                            // Description
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Description")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(theme.textPrimary)
                                
                                Text(sheet.description)
                                    .font(.system(size: 16))
                                    .foregroundColor(theme.textSecondary)
                                    .lineSpacing(4)
                            }
                            .padding(20)
                            .background(theme.cardColor)
                            .cornerRadius(16)
                            .padding(.horizontal, 20)
                            
                            // Points clés
                            if !sheet.keyPoints.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Points Clés")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(theme.textPrimary)
                                    
                                    ForEach(sheet.keyPoints, id: \.self) { point in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "star.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(theme.warningColor)
                                                .padding(.top, 2)
                                            
                                            Text(point)
                                                .font(.system(size: 15))
                                                .foregroundColor(theme.textSecondary)
                                        }
                                    }
                                }
                                .padding(20)
                                .background(theme.cardColor)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                            }
                            
                            // Spécifications techniques
                            if !sheet.technicalSpecs.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Spécifications Techniques")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(theme.textPrimary)
                                    
                                    ForEach(sheet.technicalSpecs, id: \.self) { spec in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "gearshape.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(theme.primaryColor)
                                                .padding(.top, 2)
                                            
                                            Text(spec)
                                                .font(.system(size: 15))
                                                .foregroundColor(theme.textSecondary)
                                        }
                                    }
                                }
                                .padding(20)
                                .background(theme.cardColor)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                            }
                            
                            // Conseils de maintenance
                            if !sheet.maintenanceTips.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Conseils de Maintenance")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(theme.textPrimary)
                                    
                                    ForEach(sheet.maintenanceTips, id: \.self) { tip in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "wrench.and.screwdriver.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(theme.successColor)
                                                .padding(.top, 2)
                                            
                                            Text(tip)
                                                .font(.system(size: 15))
                                                .foregroundColor(theme.textSecondary)
                                        }
                                    }
                                }
                                .padding(20)
                                .background(theme.cardColor)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                            }
                            
                            // Problèmes courants
                            if !sheet.commonIssues.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Problèmes Courants")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(theme.textPrimary)
                                    
                                    ForEach(sheet.commonIssues, id: \.self) { issue in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(theme.warningColor)
                                                .padding(.top, 2)
                                            
                                            Text(issue)
                                                .font(.system(size: 15))
                                                .foregroundColor(theme.textSecondary)
                                        }
                                    }
                                }
                                .padding(20)
                                .background(theme.cardColor)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                            }
                            
                            // Bouton régénérer
                            Button {
                                Task {
                                    do {
                                        educationalSheet = try await aiService.regenerateEducationalSheet(for: part.name)
                                    } catch {
                                        errorMessage = error.localizedDescription
                                    }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.clockwise")
                                    Text("Régénérer la fiche")
                                }
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(theme.accentGradient)
                                .cornerRadius(12)
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                        .padding(.vertical, 10)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fermer") {
                        dismiss()
                    }
                    .foregroundColor(theme.primaryColor)
                }
            }
            .task {
                await loadEducationalSheet()
            }
        }
    }
    
    private func loadEducationalSheet() async {
        isLoading = true
        errorMessage = nil
        
        do {
            educationalSheet = try await aiService.generateEducationalSheet(for: part.name)
        } catch {
            errorMessage = "Erreur lors de la génération: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}

