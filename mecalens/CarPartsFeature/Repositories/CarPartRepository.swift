//
//  CarPartRepository.swift
//  MecaLens
//

import Foundation

@MainActor
final class CarPartRepository: ObservableObject {
    @Published private(set) var parts: [CarPart] = []

    private let decoder: JSONDecoder
    private let bundle: Bundle
    private let fallbackFolderName = "Admin"
    private let jsonFileName = "carparts"

    init(bundle: Bundle = .main, decoder: JSONDecoder = JSONDecoder()) {
        self.bundle = bundle
        self.decoder = decoder
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadParts() async throws {
        if let bundleURL = bundle.url(forResource: jsonFileName, withExtension: "json") {
            try await load(from: bundleURL)
            return
        }

        if let adminURL = adminFolderURL()?.appendingPathComponent("\(jsonFileName).json"),
           FileManager.default.fileExists(atPath: adminURL.path) {
            try await load(from: adminURL)
            return
        }

        throw NSError(domain: "CarPartRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "carparts.json introuvable dans le bundle ou le dossier Admin."])
    }

    func reload(from url: URL) async throws {
        try await load(from: url)
    }

    private func load(from url: URL) async throws {
        let data = try Data(contentsOf: url)
        let decoded = try decoder.decode([CarPart].self, from: data)
        parts = decoded
    }

    func imageURL(for resource: String) -> URL? {
        if resource.hasPrefix("http") {
            return URL(string: resource)
        }

        // Essayer d'abord avec le chemin complet depuis carParts/pieces
        if let piecesURL = piecesFolderURL()?.appendingPathComponent(resource),
           FileManager.default.fileExists(atPath: piecesURL.path) {
            return piecesURL
        }

        // Essayer dans le bundle
        if let bundleURL = bundle.url(forResource: resource, withExtension: nil) {
            return bundleURL
        }

        // Essayer chemin relatif dans le bundle
        let relativeURL = bundle.resourceURL?.appendingPathComponent(resource)
        if let relativeURL, FileManager.default.fileExists(atPath: relativeURL.path) {
            return relativeURL
        }

        // Essayer dans le dossier Admin
        if let adminURL = adminFolderURL()?.appendingPathComponent(resource),
           FileManager.default.fileExists(atPath: adminURL.path) {
            return adminURL
        }

        return nil
    }
    
    private func piecesFolderURL() -> URL? {
        // Chercher le dossier carParts/pieces dans le bundle ou Documents
        if let bundleURL = bundle.resourceURL?.appendingPathComponent("carParts/pieces", isDirectory: true),
           FileManager.default.fileExists(atPath: bundleURL.path) {
            return bundleURL
        }
        
        // Essayer dans Documents
        if let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let piecesURL = documentsURL.appendingPathComponent("carParts/pieces", isDirectory: true)
            if FileManager.default.fileExists(atPath: piecesURL.path) {
                return piecesURL
            }
        }
        
        // Essayer le chemin absolu depuis le projet (pour développement)
        let currentPath = #file
        if let projectRoot = URL(fileURLWithPath: currentPath)
            .deletingLastPathComponent() // CarPartsFeature/Repositories
            .deletingLastPathComponent() // CarPartsFeature
            .deletingLastPathComponent() // mecaLens
            .appendingPathComponent("carParts/pieces", isDirectory: true),
           FileManager.default.fileExists(atPath: projectRoot.path) {
            return projectRoot
        }
        
        return nil
    }

    private func adminFolderURL() -> URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(fallbackFolderName, isDirectory: true)
    }

#if DEBUG
    func inject(parts: [CarPart]) {
        self.parts = parts
    }
#endif
}

