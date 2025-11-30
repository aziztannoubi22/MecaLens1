#!/usr/bin/env swift

//
//  GenerateCarPartsJSON.swift
//  Script pour générer le JSON des pièces à partir des dossiers
//
//  Usage: swift GenerateCarPartsJSON.swift
//

import Foundation

// Copie de la structure CarPart pour le script
struct CarPartJSON: Codable {
    let id: String
    let name: String
    let category: String
    let shortDescription: String
    let longDescription: String
    let tags: [String]
    let images: [String]
    let lastUpdated: String
}

// Fonction principale
func generateCarPartsJSON() {
    let fileManager = FileManager.default
    let currentDirectory = fileManager.currentDirectoryPath
    let piecesPath = "\(currentDirectory)/mecaLens/carParts/pieces"
    
    guard fileManager.fileExists(atPath: piecesPath) else {
        print("❌ Erreur: Le dossier 'pieces' n'existe pas à: \(piecesPath)")
        return
    }
    
    print("🔍 Scan du dossier: \(piecesPath)")
    
    var parts: [CarPartJSON] = []
    var processedParts: Set<String> = []
    
    // Parcourir tous les dossiers
    if let enumerator = fileManager.enumerator(atPath: piecesPath) {
        var directories: [String: [String]] = [:]
        
        for path in enumerator {
            guard let pathString = path as? String else { continue }
            
            let fullPath = "\(piecesPath)/\(pathString)"
            var isDirectory: ObjCBool = false
            fileManager.fileExists(atPath: fullPath, isDirectory: &isDirectory)
            
            if !isDirectory.boolValue {
                // C'est un fichier
                let pathComponents = pathString.components(separatedBy: "/")
                guard pathComponents.count >= 2 else { continue }
                
                let fileName = pathComponents.last ?? ""
                let ext = (fileName as NSString).pathExtension.lowercased()
                
                guard ext == "jpeg" || ext == "jpg" || ext == "webp" || ext == "png" else {
                    continue
                }
                
                // Le nom de la pièce est le dernier dossier
                let pieceName = pathComponents[pathComponents.count - 2]
                let categoryPath = pathComponents.prefix(pathComponents.count - 2).joined(separator: "/")
                
                if directories[pieceName] == nil {
                    directories[pieceName] = []
                }
                directories[pieceName]?.append(pathString)
            }
        }
        
        // Créer les pièces
        for (pieceName, imagePaths) in directories {
            let sortedImages = imagePaths.sorted()
            let partId = createPartId(from: pieceName, categoryPath: sortedImages.first?.components(separatedBy: "/").dropLast().joined(separator: "-") ?? "")
            
            if processedParts.contains(partId) {
                continue
            }
            
            let category = identifyCategory(from: sortedImages.first ?? "")
            let educationalInfo = getEducationalInfo(for: pieceName.lowercased())
            
            let part = CarPartJSON(
                id: partId,
                name: formatPartName(pieceName),
                category: category,
                shortDescription: educationalInfo.description,
                longDescription: generateLongDescription(for: pieceName, info: educationalInfo),
                tags: generateTags(for: pieceName, category: category),
                images: sortedImages,
                lastUpdated: ISO8601DateFormatter().string(from: Date())
            )
            
            parts.append(part)
            processedParts.insert(partId)
        }
    }
    
    // Trier par nom
    parts.sort { $0.name < $1.name }
    
    // Générer le JSON
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    
    do {
        let jsonData = try encoder.encode(parts)
        let outputPath = "\(currentDirectory)/mecaLens/CarPartsFeature/Resources/carparts.json"
        
        try jsonData.write(to: URL(fileURLWithPath: outputPath))
        
        print("✅ Succès! \(parts.count) pièces générées dans: \(outputPath)")
        print("\n📊 Statistiques:")
        let categories = Dictionary(grouping: parts, by: { $0.category })
        for (category, categoryParts) in categories.sorted(by: { $0.key < $1.key }) {
            print("  • \(category): \(categoryParts.count) pièces")
        }
    } catch {
        print("❌ Erreur lors de l'écriture du JSON: \(error)")
    }
}

// Fonctions utilitaires
func createPartId(from pieceName: String, categoryPath: String) -> String {
    let base = "\(categoryPath)-\(pieceName)".lowercased()
    return base
        .replacingOccurrences(of: " ", with: "-")
        .replacingOccurrences(of: "/", with: "-")
        .replacingOccurrences(of: "(", with: "")
        .replacingOccurrences(of: ")", with: "")
        .replacingOccurrences(of: "é", with: "e")
        .replacingOccurrences(of: "è", with: "e")
        .replacingOccurrences(of: "à", with: "a")
}

func identifyCategory(from path: String) -> String {
    let lower = path.lowercased()
    if lower.contains("moteur") { return "Moteur" }
    if lower.contains("systeme electrique") || lower.contains("électrique") { return "Système électrique" }
    if lower.contains("filtre") { return "Filtration" }
    if lower.contains("radiateur") { return "Refroidissement" }
    if lower.contains("pompe") && lower.contains("eau") { return "Refroidissement" }
    if lower.contains("thermostat") { return "Refroidissement" }
    if lower.contains("turbo") { return "Suralimentation" }
    if lower.contains("ventilateur") { return "Refroidissement" }
    if lower.contains("vase") { return "Refroidissement" }
    if lower.contains("liquide") { return "Refroidissement" }
    if lower.contains("durite") { return "Refroidissement" }
    if lower.contains("capteur") && lower.contains("température") { return "Refroidissement" }
    if lower.contains("chauffage") { return "Chauffage" }
    return "Autre"
}

func formatPartName(_ name: String) -> String {
    return name
        .replacingOccurrences(of: "_", with: " ")
        .split(separator: " ")
        .map { $0.capitalized }
        .joined(separator: " ")
}

func getEducationalInfo(for pieceName: String) -> (description: String, specs: [String], maintenance: String) {
    let lowerName = pieceName.lowercased()
    
    if lowerName.contains("radiateur") {
        return (
            description: "Le radiateur est un échangeur de chaleur essentiel du système de refroidissement. Il dissipe la chaleur du liquide de refroidissement avant qu'il ne retourne au moteur.",
            specs: [
                "Matériau: Aluminium, Cuivre ou Plastique",
                "Température de fonctionnement: 80-100°C",
                "Pression: 1.0-1.5 bar",
                "Durée de vie: 8-12 ans"
            ],
            maintenance: "Vérifiez régulièrement le niveau de liquide de refroidissement. Nettoyez les ailettes tous les 2 ans. Remplacez si fuite ou corrosion visible."
        )
    }
    
    if lowerName.contains("alternateur") {
        return (
            description: "L'alternateur convertit l'énergie mécanique du moteur en énergie électrique pour charger la batterie et alimenter les systèmes électriques du véhicule.",
            specs: [
                "Tension: 12V ou 24V",
                "Puissance: 80-200A selon modèle",
                "Régulation: 13.8-14.4V",
                "Durée de vie: 100 000-150 000 km"
            ],
            maintenance: "Vérifiez la tension de charge tous les 6 mois. Contrôlez les courroies d'entraînement. Remplacez si bruit anormal ou charge insuffisante."
        )
    }
    
    if lowerName.contains("pompe") && lowerName.contains("eau") {
        return (
            description: "La pompe à eau fait circuler le liquide de refroidissement dans le système pour maintenir la température optimale du moteur.",
            specs: [
                "Type: Mécanique ou Électrique",
                "Débit: 50-120 L/min",
                "Température max: 120°C",
                "Durée de vie: 80 000-120 000 km"
            ],
            maintenance: "Vérifiez les fuites régulièrement. Remplacez la pompe avec la courroie de distribution. Contrôlez le roulement tous les 2 ans."
        )
    }
    
    if lowerName.contains("thermostat") {
        return (
            description: "Le thermostat régule la température du moteur en contrôlant le flux de liquide de refroidissement vers le radiateur.",
            specs: [
                "Type: Mécanique ou Électronique",
                "Température d'ouverture: 82-95°C",
                "Plage de fonctionnement: 80-110°C",
                "Durée de vie: 5-7 ans"
            ],
            maintenance: "Testez l'ouverture tous les 2 ans. Remplacez si moteur surchauffe ou ne chauffe pas. Vérifiez le joint d'étanchéité."
        )
    }
    
    if lowerName.contains("turbo") {
        return (
            description: "Le turbo augmente la puissance du moteur en comprimant l'air d'admission, permettant plus d'oxygène pour la combustion.",
            specs: [
                "Type: Simple, Twin-Scroll, Variable Geometry",
                "Pression: 0.8-2.5 bar",
                "Régime max: 100 000-200 000 rpm",
                "Durée de vie: 150 000-200 000 km"
            ],
            maintenance: "Changez l'huile moteur régulièrement (tous les 10 000 km). Laissez refroidir après utilisation intensive. Vérifiez les durites et joints."
        )
    }
    
    if lowerName.contains("batterie") {
        return (
            description: "La batterie fournit l'énergie électrique nécessaire au démarrage et alimente les systèmes électriques lorsque le moteur est arrêté.",
            specs: [
                "Type: Plomb-acide, AGM, Lithium-Ion",
                "Tension: 12V",
                "Capacité: 40-100 Ah",
                "Durée de vie: 3-5 ans"
            ],
            maintenance: "Vérifiez le niveau d'électrolyte (batteries classiques). Nettoyez les bornes tous les 6 mois. Chargez si véhicule inutilisé plus de 2 semaines."
        )
    }
    
    if lowerName.contains("filtre") && lowerName.contains("air") {
        return (
            description: "Le filtre à air protège le moteur en retenant les particules et impuretés présentes dans l'air d'admission.",
            specs: [
                "Type: Papier, Mousse, Conique, Sport",
                "Efficacité: 99%+ particules > 5μm",
                "Durée de vie: 15 000-30 000 km",
                "Perte de charge: < 2.5 kPa"
            ],
            maintenance: "Inspectez tous les 10 000 km. Remplacez si sale ou endommagé. Nettoyez les filtres réutilisables selon instructions."
        )
    }
    
    if lowerName.contains("filtre") && lowerName.contains("huile") {
        return (
            description: "Le filtre à huile élimine les impuretés et particules métalliques de l'huile moteur pour protéger les composants internes.",
            specs: [
                "Type: Cartouche, Spin-on, Métallique",
                "Efficacité: 99%+ particules > 20μm",
                "Durée de vie: 10 000-15 000 km",
                "Pression max: 10-15 bar"
            ],
            maintenance: "Remplacez à chaque vidange d'huile. Utilisez un filtre de qualité. Vérifiez le joint d'étanchéité avant installation."
        )
    }
    
    if lowerName.contains("filtre") && lowerName.contains("carburant") {
        return (
            description: "Le filtre à carburant protège le système d'injection en retenant les impuretés et l'eau présentes dans le carburant.",
            specs: [
                "Type: Essence, Diesel, Haute Pression",
                "Efficacité: 99%+ particules > 3μm",
                "Durée de vie: 30 000-60 000 km",
                "Pression max: 3-6 bar (essence), 10-15 bar (diesel)"
            ],
            maintenance: "Remplacez selon les préconisations constructeur. Pour diesel, vérifiez le séparateur d'eau. Ne jamais rouler avec un filtre encrassé."
        )
    }
    
    if lowerName.contains("bobine") {
        return (
            description: "La bobine d'allumage transforme la basse tension de la batterie en haute tension nécessaire pour créer l'étincelle aux bougies.",
            specs: [
                "Type: Classique, Haute Performance, Sur Bougie",
                "Tension secondaire: 15 000-40 000V",
                "Tension primaire: 12V",
                "Durée de vie: 80 000-120 000 km"
            ],
            maintenance: "Vérifiez la résistance tous les 2 ans. Remplacez si ratés d'allumage. Contrôlez les connexions et l'isolation."
        )
    }
    
    if lowerName.contains("demarreur") || lowerName.contains("démarreur") {
        return (
            description: "Le démarreur utilise l'énergie de la batterie pour faire tourner le moteur et permettre son démarrage.",
            specs: [
                "Type: Classique, Réduction, Intégré",
                "Puissance: 1.0-2.5 kW",
                "Tension: 12V",
                "Durée de vie: 100 000-150 000 démarrages"
            ],
            maintenance: "Vérifiez la batterie régulièrement. Contrôlez les connexions électriques. Remplacez si bruit anormal ou démarrage difficile."
        )
    }
    
    if lowerName.contains("ventilateur") {
        return (
            description: "Le ventilateur force le passage d'air à travers le radiateur pour améliorer le refroidissement, surtout à basse vitesse.",
            specs: [
                "Type: Mécanique ou Électrique",
                "Diamètre: 30-50 cm",
                "Vitesse: 2000-4000 rpm",
                "Durée de vie: 8-10 ans"
            ],
            maintenance: "Vérifiez le fonctionnement tous les 6 mois. Nettoyez les pales. Remplacez si bruit anormal ou ne démarre pas."
        )
    }
    
    if lowerName.contains("vase") {
        return (
            description: "Le vase d'expansion permet au liquide de refroidissement de se dilater sans créer de surpression dans le système.",
            specs: [
                "Capacité: 1-3 litres",
                "Pression: 0.5-1.5 bar",
                "Température max: 120°C",
                "Durée de vie: 8-10 ans"
            ],
            maintenance: "Vérifiez le niveau régulièrement. Contrôlez l'étanchéité du bouchon. Remplacez si fissure ou fuite visible."
        )
    }
    
    // Par défaut
    return (
        description: "Pièce automobile essentielle pour le bon fonctionnement du véhicule.",
        specs: ["Spécifications techniques disponibles sur demande"],
        maintenance: "Suivez les préconisations du constructeur pour l'entretien de cette pièce."
    )
}

func generateLongDescription(for pieceName: String, info: (description: String, specs: [String], maintenance: String)) -> String {
    var description = info.description + "\n\n"
    description += "**Spécifications techniques:**\n"
    for spec in info.specs {
        description += "• \(spec)\n"
    }
    description += "\n**Entretien:**\n"
    description += info.maintenance
    return description
}

func generateTags(for pieceName: String, category: String) -> [String] {
    var tags: [String] = [category.lowercased()]
    let lowerName = pieceName.lowercased()
    
    if lowerName.contains("électrique") || lowerName.contains("electrique") {
        tags.append("électrique")
    }
    if lowerName.contains("performance") || lowerName.contains("sport") {
        tags.append("performance")
    }
    if lowerName.contains("turbo") {
        tags.append("suralimentation")
    }
    if lowerName.contains("filtre") {
        tags.append("filtration")
    }
    
    return tags
}

// Exécuter le script
generateCarPartsJSON()

