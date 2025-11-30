//
//  GlobalSearchService.swift
//  mecaLens1
//
//  Service de recherche globale dans toute l'application
//

import Foundation
import SwiftUI

// Import des types nécessaires
// CarPart et CarPartRepository sont dans CarPartsFeature

// MARK: - Search Result Model
enum SearchResultType {
    case quiz
    case carPart
    case part
    case category
}

struct SearchResult: Identifiable {
    let id: UUID
    let type: SearchResultType
    let title: String
    let subtitle: String?
    let icon: String
    let category: String?
    
    // Données pour la navigation
    let quiz: Quiz?
    let carPartId: String? // ID de la pièce de la bibliothèque
    let part: Part?
    
    init(quiz: Quiz) {
        self.id = UUID()
        self.type = .quiz
        self.title = quiz.title
        self.subtitle = "\(quiz.questionsCount) questions"
        self.icon = quiz.icon
        self.category = nil
        self.quiz = quiz
        self.carPartId = nil
        self.part = nil
    }
    
    init(carPartName: String, carPartId: String, category: String, description: String) {
        self.id = UUID()
        self.type = .carPart
        self.title = carPartName
        self.subtitle = description
        self.icon = "wrench.and.screwdriver.fill"
        self.category = category
        self.quiz = nil
        self.carPartId = carPartId
        self.part = nil
    }
    
    init(part: Part) {
        self.id = UUID()
        self.type = .part
        self.title = part.name
        self.subtitle = part.category
        self.icon = part.icon
        self.category = part.category
        self.quiz = nil
        self.carPartId = nil
        self.part = part
    }
}

// MARK: - Global Search Service
@MainActor
class GlobalSearchService: ObservableObject {
    @Published var searchResults: [SearchResult] = []
    @Published var isSearching = false
    
    private var carPartRepository: Any?
    private var allCarParts: [(id: String, name: String, category: String, description: String, tags: [String])] = []
    
    init() {
        Task {
            await loadCarParts()
        }
    }
    
    private func loadCarParts() async {
        // Charger les CarParts si disponibles
        // Pour l'instant, on utilise une approche simple sans dépendance directe
        // Les CarParts seront chargés dynamiquement si le module est disponible
        do {
            // Essayer de charger depuis le repository si disponible
            if let repository = try? await loadCarPartRepository() {
                await loadFromRepository(repository)
            }
        } catch {
            print("Erreur chargement car parts: \(error)")
        }
    }
    
    private func loadCarPartRepository() async throws -> Any? {
        // Utiliser la réflexion pour charger le repository si disponible
        return nil // Pour l'instant, on retourne nil
    }
    
    private func loadFromRepository(_ repository: Any) async {
        // Charger depuis le repository
    }
    
    func search(query: String) {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        var results: [SearchResult] = []
        let lowerQuery = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Recherche dans les Quiz
        let allQuizzes = quizzes + [
            Quiz(title: "Système de refroidissement", icon: "thermometer", questionsCount: 15),
            Quiz(title: "Transmission manuelle", icon: "gearshape.2.fill", questionsCount: 15),
            Quiz(title: "Système électrique avancé", icon: "bolt.circle.fill", questionsCount: 15),
            Quiz(title: "Diagnostic moteur", icon: "wrench.and.screwdriver.fill", questionsCount: 15),
            Quiz(title: "Carrosserie et peinture", icon: "paintbrush.fill", questionsCount: 15),
            Quiz(title: "Climatisation", icon: "snowflake", questionsCount: 15)
        ]
        
        for quiz in allQuizzes {
            if quiz.title.localizedCaseInsensitiveContains(lowerQuery) {
                results.append(SearchResult(quiz: quiz))
            }
        }
        
        // Recherche dans les CarParts (bibliothèque)
        for carPart in allCarParts {
            if carPart.name.localizedCaseInsensitiveContains(lowerQuery) ||
               carPart.category.localizedCaseInsensitiveContains(lowerQuery) ||
               carPart.description.localizedCaseInsensitiveContains(lowerQuery) ||
               carPart.tags.contains(where: { $0.localizedCaseInsensitiveContains(lowerQuery) }) {
                results.append(SearchResult(
                    carPartName: carPart.name,
                    carPartId: carPart.id,
                    category: carPart.category,
                    description: carPart.description
                ))
            }
        }
        
        // Recherche dans les Parts (récentes et recommandées)
        let allParts = recentParts + recommendedParts
        for part in allParts {
            if part.name.localizedCaseInsensitiveContains(lowerQuery) ||
               part.category?.localizedCaseInsensitiveContains(lowerQuery) ?? false {
                results.append(SearchResult(part: part))
            }
        }
        
        // Trier par pertinence (titre exact d'abord, puis par type)
        results.sort { result1, result2 in
            let exact1 = result1.title.lowercased() == lowerQuery
            let exact2 = result2.title.lowercased() == lowerQuery
            if exact1 != exact2 {
                return exact1
            }
            return result1.title < result2.title
        }
        
        searchResults = results
        isSearching = false
    }
    
    func clearSearch() {
        searchResults = []
    }
}

