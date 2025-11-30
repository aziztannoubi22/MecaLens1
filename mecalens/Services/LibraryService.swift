//
//  LibraryService.swift
//  mecaLens1
//
//  Service pour charger et organiser les pièces depuis carParts/pieces
//

import Foundation

// MARK: - Library Category
struct LibraryCategory: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let parts: [LibraryPart]
    
    var partsCount: Int {
        parts.count
    }
}

// MARK: - Library Part
struct LibraryPart: Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let images: [String]
    let shortDescription: String
    let longDescription: String
    let tags: [String]
    
    var primaryImage: String? {
        images.first
    }
}

// MARK: - Library Service
@MainActor
class LibraryService: ObservableObject {
    @Published var categories: [LibraryCategory] = []
    @Published var allParts: [LibraryPart] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let piecesFolderPath = "carParts/pieces"
    
    func loadLibrary() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Charger depuis carparts.json
            try await loadFromJSON()
            
            // Organiser par catégories
            organizeByCategories()
        } catch {
            errorMessage = "Erreur lors du chargement: \(error.localizedDescription)"
            print("Erreur LibraryService: \(error)")
        }
        
        isLoading = false
    }
    
    private func loadFromJSON() async throws {
        guard let jsonURL = Bundle.main.url(forResource: "carparts", withExtension: "json", subdirectory: "CarPartsFeature/Resources") else {
            // Essayer chemin alternatif
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let jsonPath = documentsPath.appendingPathComponent("carparts.json")
            
            if FileManager.default.fileExists(atPath: jsonPath.path) {
                let data = try Data(contentsOf: jsonPath)
                let parts = try JSONDecoder().decode([CarPartJSON].self, from: data)
                allParts = parts.map { convertToLibraryPart($0) }
                return
            }
            
            throw NSError(domain: "LibraryService", code: 1, userInfo: [NSLocalizedDescriptionKey: "carparts.json introuvable"])
        }
        
        let data = try Data(contentsOf: jsonURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let parts = try decoder.decode([CarPartJSON].self, from: data)
        allParts = parts.map { convertToLibraryPart($0) }
    }
    
    private func convertToLibraryPart(_ json: CarPartJSON) -> LibraryPart {
        LibraryPart(
            id: json.id,
            name: json.name,
            category: json.category,
            images: json.images,
            shortDescription: json.shortDescription,
            longDescription: json.longDescription,
            tags: json.tags
        )
    }
    
    private func organizeByCategories() {
        var categoriesDict: [String: [LibraryPart]] = [:]
        
        for part in allParts {
            if categoriesDict[part.category] == nil {
                categoriesDict[part.category] = []
            }
            categoriesDict[part.category]?.append(part)
        }
        
        categories = categoriesDict.map { categoryName, parts in
            LibraryCategory(
                id: categoryName.lowercased().replacingOccurrences(of: " ", with: "-"),
                name: categoryName,
                icon: iconForCategory(categoryName),
                parts: parts.sorted { $0.name < $1.name }
            )
        }.sorted { $0.name < $1.name }
    }
    
    private func iconForCategory(_ category: String) -> String {
        switch category.lowercased() {
        case "moteur":
            return "engine.fill"
        case "système électrique", "systeme electrique":
            return "bolt.fill"
        case "refroidissement":
            return "thermometer"
        case "filtration", "filtres":
            return "drop.fill"
        case "suralimentation":
            return "wind"
        default:
            return "wrench.and.screwdriver.fill"
        }
    }
    
    func getImageURL(for imagePath: String) -> URL? {
        // Chercher dans le bundle
        if let bundleURL = Bundle.main.url(forResource: imagePath, withExtension: nil, subdirectory: piecesFolderPath) {
            return bundleURL
        }
        
        // Chercher dans Documents
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fullPath = documentsPath.appendingPathComponent(piecesFolderPath).appendingPathComponent(imagePath)
        if FileManager.default.fileExists(atPath: fullPath.path) {
            return fullPath
        }
        
        // Chercher dans le projet (pour développement)
        let projectPath = URL(fileURLWithPath: #file)
            .deletingLastPathComponent() // Services
            .deletingLastPathComponent() // mecaLens
            .appendingPathComponent(piecesFolderPath)
            .appendingPathComponent(imagePath)
        if FileManager.default.fileExists(atPath: projectPath.path) {
            return projectPath
        }
        
        return nil
    }
}

// MARK: - JSON Model
private struct CarPartJSON: Codable {
    let id: String
    let name: String
    let category: String
    let shortDescription: String
    let longDescription: String
    let tags: [String]
    let images: [String]
    let lastUpdated: Date?
}

