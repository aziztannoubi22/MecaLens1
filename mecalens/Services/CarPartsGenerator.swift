//
//  CarPartsGenerator.swift
//  mecaLens1
//
//  Service pour générer le JSON des pièces à partir des dossiers
//

import Foundation

struct CarPartsGenerator {
    
    // Mapping des catégories principales
    static let categoryMapping: [String: String] = [
        "moteur": "Moteur",
        "systeme electrique": "Système électrique",
        "filtres": "Filtration",
        "radiateur": "Refroidissement",
        "pompe a eau": "Refroidissement",
        "thermostat": "Refroidissement",
        "turbo": "Suralimentation",
        "Ventilateur de radiateur": "Refroidissement",
        "Vase d'expansion": "Refroidissement",
        "Liquide de refroidissement": "Refroidissement",
        "Durites de refroidissement": "Refroidissement",
        "Capteur de température": "Refroidissement",
        "Radiateur de chauffage": "Chauffage"
    ]
    
    // Informations éducatives pour chaque type de pièce
    static let educationalInfo: [String: (title: String, description: String, specs: [String], maintenance: String)] = [
        "radiateur": (
            title: "Radiateur Automobile",
            description: "Le radiateur est un échangeur de chaleur essentiel du système de refroidissement. Il dissipe la chaleur du liquide de refroidissement avant qu'il ne retourne au moteur.",
            specs: [
                "Matériau: Aluminium, Cuivre ou Plastique",
                "Température de fonctionnement: 80-100°C",
                "Pression: 1.0-1.5 bar",
                "Durée de vie: 8-12 ans"
            ],
            maintenance: "Vérifiez régulièrement le niveau de liquide de refroidissement. Nettoyez les ailettes tous les 2 ans. Remplacez si fuite ou corrosion visible."
        ),
        "alternateur": (
            title: "Alternateur Automobile",
            description: "L'alternateur convertit l'énergie mécanique du moteur en énergie électrique pour charger la batterie et alimenter les systèmes électriques du véhicule.",
            specs: [
                "Tension: 12V ou 24V",
                "Puissance: 80-200A selon modèle",
                "Régulation: 13.8-14.4V",
                "Durée de vie: 100 000-150 000 km"
            ],
            maintenance: "Vérifiez la tension de charge tous les 6 mois. Contrôlez les courroies d'entraînement. Remplacez si bruit anormal ou charge insuffisante."
        ),
        "pompe a eau": (
            title: "Pompe à Eau",
            description: "La pompe à eau fait circuler le liquide de refroidissement dans le système pour maintenir la température optimale du moteur.",
            specs: [
                "Type: Mécanique ou Électrique",
                "Débit: 50-120 L/min",
                "Température max: 120°C",
                "Durée de vie: 80 000-120 000 km"
            ],
            maintenance: "Vérifiez les fuites régulièrement. Remplacez la pompe avec la courroie de distribution. Contrôlez le roulement tous les 2 ans."
        ),
        "thermostat": (
            title: "Thermostat",
            description: "Le thermostat régule la température du moteur en contrôlant le flux de liquide de refroidissement vers le radiateur.",
            specs: [
                "Type: Mécanique ou Électronique",
                "Température d'ouverture: 82-95°C",
                "Plage de fonctionnement: 80-110°C",
                "Durée de vie: 5-7 ans"
            ],
            maintenance: "Testez l'ouverture tous les 2 ans. Remplacez si moteur surchauffe ou ne chauffe pas. Vérifiez le joint d'étanchéité."
        ),
        "turbo": (
            title: "Turbo-compresseur",
            description: "Le turbo augmente la puissance du moteur en comprimant l'air d'admission, permettant plus d'oxygène pour la combustion.",
            specs: [
                "Type: Simple, Twin-Scroll, Variable Geometry",
                "Pression: 0.8-2.5 bar",
                "Régime max: 100 000-200 000 rpm",
                "Durée de vie: 150 000-200 000 km"
            ],
            maintenance: "Changez l'huile moteur régulièrement (tous les 10 000 km). Laissez refroidir après utilisation intensive. Vérifiez les durites et joints."
        ),
        "batterie": (
            title: "Batterie Automobile",
            description: "La batterie fournit l'énergie électrique nécessaire au démarrage et alimente les systèmes électriques lorsque le moteur est arrêté.",
            specs: [
                "Type: Plomb-acide, AGM, Lithium-Ion",
                "Tension: 12V",
                "Capacité: 40-100 Ah",
                "Durée de vie: 3-5 ans"
            ],
            maintenance: "Vérifiez le niveau d'électrolyte (batteries classiques). Nettoyez les bornes tous les 6 mois. Chargez si véhicule inutilisé plus de 2 semaines."
        ),
        "filtre a air": (
            title: "Filtre à Air",
            description: "Le filtre à air protège le moteur en retenant les particules et impuretés présentes dans l'air d'admission.",
            specs: [
                "Type: Papier, Mousse, Conique, Sport",
                "Efficacité: 99%+ particules > 5μm",
                "Durée de vie: 15 000-30 000 km",
                "Perte de charge: < 2.5 kPa"
            ],
            maintenance: "Inspectez tous les 10 000 km. Remplacez si sale ou endommagé. Nettoyez les filtres réutilisables selon instructions."
        ),
        "filtre a huile": (
            title: "Filtre à Huile",
            description: "Le filtre à huile élimine les impuretés et particules métalliques de l'huile moteur pour protéger les composants internes.",
            specs: [
                "Type: Cartouche, Spin-on, Métallique",
                "Efficacité: 99%+ particules > 20μm",
                "Durée de vie: 10 000-15 000 km",
                "Pression max: 10-15 bar"
            ],
            maintenance: "Remplacez à chaque vidange d'huile. Utilisez un filtre de qualité. Vérifiez le joint d'étanchéité avant installation."
        ),
        "filtre a carburant": (
            title: "Filtre à Carburant",
            description: "Le filtre à carburant protège le système d'injection en retenant les impuretés et l'eau présentes dans le carburant.",
            specs: [
                "Type: Essence, Diesel, Haute Pression",
                "Efficacité: 99%+ particules > 3μm",
                "Durée de vie: 30 000-60 000 km",
                "Pression max: 3-6 bar (essence), 10-15 bar (diesel)"
            ],
            maintenance: "Remplacez selon les préconisations constructeur. Pour diesel, vérifiez le séparateur d'eau. Ne jamais rouler avec un filtre encrassé."
        ),
        "bobine d'allumage": (
            title: "Bobine d'Allumage",
            description: "La bobine d'allumage transforme la basse tension de la batterie en haute tension nécessaire pour créer l'étincelle aux bougies.",
            specs: [
                "Type: Classique, Haute Performance, Sur Bougie",
                "Tension secondaire: 15 000-40 000V",
                "Tension primaire: 12V",
                "Durée de vie: 80 000-120 000 km"
            ],
            maintenance: "Vérifiez la résistance tous les 2 ans. Remplacez si ratés d'allumage. Contrôlez les connexions et l'isolation."
        ),
        "demarreur": (
            title: "Démarreur",
            description: "Le démarreur utilise l'énergie de la batterie pour faire tourner le moteur et permettre son démarrage.",
            specs: [
                "Type: Classique, Réduction, Intégré",
                "Puissance: 1.0-2.5 kW",
                "Tension: 12V",
                "Durée de vie: 100 000-150 000 démarrages"
            ],
            maintenance: "Vérifiez la batterie régulièrement. Contrôlez les connexions électriques. Remplacez si bruit anormal ou démarrage difficile."
        ),
        "ventilateur de radiateur": (
            title: "Ventilateur de Radiateur",
            description: "Le ventilateur force le passage d'air à travers le radiateur pour améliorer le refroidissement, surtout à basse vitesse.",
            specs: [
                "Type: Mécanique ou Électrique",
                "Diamètre: 30-50 cm",
                "Vitesse: 2000-4000 rpm",
                "Durée de vie: 8-10 ans"
            ],
            maintenance: "Vérifiez le fonctionnement tous les 6 mois. Nettoyez les pales. Remplacez si bruit anormal ou ne démarre pas."
        ),
        "vase d'expansion": (
            title: "Vase d'Expansion",
            description: "Le vase d'expansion permet au liquide de refroidissement de se dilater sans créer de surpression dans le système.",
            specs: [
                "Capacité: 1-3 litres",
                "Pression: 0.5-1.5 bar",
                "Température max: 120°C",
                "Durée de vie: 8-10 ans"
            ],
            maintenance: "Vérifiez le niveau régulièrement. Contrôlez l'étanchéité du bouchon. Remplacez si fissure ou fuite visible."
        )
    ]
    
    static func generateCarPartsJSON(from basePath: String) -> [CarPart] {
        var parts: [CarPart] = []
        let fileManager = FileManager.default
        let baseURL = URL(fileURLWithPath: basePath)
        
        guard let enumerator = fileManager.enumerator(at: baseURL, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else {
            return parts
        }
        
        var processedPaths: Set<String> = []
        
        for case let fileURL as URL in enumerator {
            guard let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey]),
                  resourceValues.isDirectory == false else {
                continue
            }
            
            let pathComponents = fileURL.pathComponents
            guard pathComponents.count >= 3 else { continue }
            
            // Trouver le nom de la pièce (dernier dossier avant le fichier)
            let pieceNameIndex = pathComponents.count - 2
            let pieceName = pathComponents[pieceNameIndex]
            let fileName = pathComponents.last ?? ""
            
            // Ignorer les fichiers qui ne sont pas des images
            guard fileName.lowercased().hasSuffix(".jpeg") || 
                  fileName.lowercased().hasSuffix(".jpg") ||
                  fileName.lowercased().hasSuffix(".webp") ||
                  fileName.lowercased().hasSuffix(".png") else {
                continue
            }
            
            // Construire le chemin relatif
            let relativePath = pathComponents.suffix(from: pathComponents.firstIndex(of: "pieces") ?? 0).joined(separator: "/")
            
            // Identifier la catégorie
            let category = identifyCategory(from: pathComponents)
            
            // Créer un ID unique pour cette pièce
            let partId = createPartId(from: pathComponents, pieceName: pieceName)
            
            // Vérifier si on a déjà traité cette pièce
            if processedPaths.contains(partId) {
                continue
            }
            
            // Collecter toutes les images de cette pièce
            let images = collectImages(for: pieceName, in: fileURL.deletingLastPathComponent(), fileManager: fileManager)
            
            // Générer les informations éducatives
            let educationalInfo = getEducationalInfo(for: pieceName.lowercased())
            
            // Créer la pièce
            let carPart = CarPart(
                id: partId,
                name: formatPartName(pieceName),
                category: category,
                shortDescription: educationalInfo.description,
                longDescription: generateLongDescription(for: pieceName, info: educationalInfo),
                tags: generateTags(for: pieceName, category: category),
                images: images,
                lastUpdated: Date()
            )
            
            parts.append(carPart)
            processedPaths.insert(partId)
        }
        
        return parts.sorted { $0.name < $1.name }
    }
    
    private static func identifyCategory(from pathComponents: [String]) -> String {
        for component in pathComponents {
            let lower = component.lowercased()
            if let category = categoryMapping.first(where: { lower.contains($0.key.lowercased()) })?.value {
                return category
            }
        }
        return "Autre"
    }
    
    private static func createPartId(from pathComponents: [String], pieceName: String) -> String {
        let relevantPath = pathComponents.suffix(from: max(0, pathComponents.count - 3))
        return relevantPath.joined(separator: "-").lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
    }
    
    private static func collectImages(for pieceName: String, in directory: URL, fileManager: FileManager) -> [String] {
        guard let files = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else {
            return []
        }
        
        return files
            .filter { url in
                let ext = url.pathExtension.lowercased()
                return ext == "jpeg" || ext == "jpg" || ext == "webp" || ext == "png"
            }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .map { url in
                // Construire le chemin relatif depuis carParts/pieces
                let fullPath = url.path
                if let piecesIndex = fullPath.range(of: "pieces/") {
                    return String(fullPath[piecesIndex.upperBound...])
                }
                return url.lastPathComponent
            }
    }
    
    private static func formatPartName(_ name: String) -> String {
        return name
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }
    
    private static func getEducationalInfo(for pieceName: String) -> (title: String, description: String, specs: [String], maintenance: String) {
        let lowerName = pieceName.lowercased()
        
        // Chercher une correspondance partielle
        for (key, info) in educationalInfo {
            if lowerName.contains(key) {
                return info
            }
        }
        
        // Info par défaut
        return (
            title: formatPartName(pieceName),
            description: "Pièce automobile essentielle pour le bon fonctionnement du véhicule.",
            specs: ["Spécifications techniques disponibles sur demande"],
            maintenance: "Suivez les préconisations du constructeur pour l'entretien de cette pièce."
        )
    }
    
    private static func generateLongDescription(for pieceName: String, info: (title: String, description: String, specs: [String], maintenance: String)) -> String {
        var description = info.description + "\n\n"
        description += "**Spécifications techniques:**\n"
        for spec in info.specs {
            description += "• \(spec)\n"
        }
        description += "\n**Entretien:**\n"
        description += info.maintenance
        return description
    }
    
    private static func generateTags(for pieceName: String, category: String) -> [String] {
        var tags: [String] = []
        let lowerName = pieceName.lowercased()
        
        // Tags basés sur la catégorie
        tags.append(category.lowercased())
        
        // Tags spécifiques
        if lowerName.contains("électrique") || lowerName.contains("electrique") {
            tags.append("électrique")
        }
        if lowerName.contains("performance") || lowerName.contains("sport") {
            tags.append("performance")
        }
        if lowerName.contains("oem") {
            tags.append("oem")
        }
        if lowerName.contains("turbo") {
            tags.append("suralimentation")
        }
        if lowerName.contains("filtre") {
            tags.append("filtration")
        }
        
        return tags
    }
}

