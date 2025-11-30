//
//  AIRecommendationService.swift
//  mecaLens1
//
//  Service pour générer des fiches éducatives dynamiques avec IA
//

import Foundation

// MARK: - Educational Sheet Model
struct EducationalSheet: Identifiable, Codable {
    let id: UUID
    let partName: String
    let title: String
    let description: String
    let keyPoints: [String]
    let technicalSpecs: [String]
    let maintenanceTips: [String]
    let commonIssues: [String]
    let generatedAt: Date
    let aiModel: String
    
    init(id: UUID = UUID(), partName: String, title: String, description: String, keyPoints: [String], technicalSpecs: [String], maintenanceTips: [String], commonIssues: [String], generatedAt: Date = Date(), aiModel: String = "AI-Generated") {
        self.id = id
        self.partName = partName
        self.title = title
        self.description = description
        self.keyPoints = keyPoints
        self.technicalSpecs = technicalSpecs
        self.maintenanceTips = maintenanceTips
        self.commonIssues = commonIssues
        self.generatedAt = generatedAt
        self.aiModel = aiModel
    }
}

// MARK: - AI Recommendation Service
@MainActor
class AIRecommendationService: ObservableObject {
    @Published var educationalSheets: [String: EducationalSheet] = [:]
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Configuration API (à mettre dans les paramètres de l'app)
    private let apiKey: String? = nil // Mettre votre clé API OpenAI ici
    private let apiURL = "https://api.openai.com/v1/chat/completions"
    
    // Cache pour éviter de régénérer trop souvent
    private var cache: [String: EducationalSheet] = [:]
    private let cacheExpiration: TimeInterval = 3600 // 1 heure
    
    // Templates variés pour génération locale (fallback)
    private let educationalTemplates: [String: [[String: Any]]] = [
        "Turbo": [
            [
                "title": "Turbocompresseur : La puissance à portée de main",
                "description": "Le turbocompresseur est un système de suralimentation qui révolutionne les performances moteur. En recyclant les gaz d'échappement, il force l'air dans les cylindres, augmentant ainsi la puissance disponible.",
                "keyPoints": [
                    "Augmente la puissance moteur de 30 à 50%",
                    "Réduit la consommation de carburant",
                    "Améliore le couple à bas régime"
                ],
                "technicalSpecs": [
                    "Pression de suralimentation: 0.5-2.0 bar",
                    "Température d'entrée: jusqu'à 1000°C",
                    "Vitesse de rotation: jusqu'à 250 000 tr/min"
                ],
                "maintenanceTips": [
                    "Laisser le moteur tourner au ralenti avant arrêt",
                    "Changer l'huile moteur régulièrement",
                    "Vérifier les conduits d'air et d'échappement"
                ],
                "commonIssues": [
                    "Turbo lag (délai de réponse)",
                    "Fuites d'huile au niveau des joints",
                    "Suralimentation excessive"
                ]
            ],
            [
                "title": "Turbocompresseur : Optimisation des performances",
                "description": "Le turbo transforme l'énergie des gaz d'échappement en puissance supplémentaire. Cette technologie permet aux petits moteurs de rivaliser avec des moteurs plus volumineux tout en restant économes.",
                "keyPoints": [
                    "Système de recyclage des gaz d'échappement",
                    "Intercooler pour refroidir l'air comprimé",
                "Wastegate pour réguler la pression"
                ],
                "technicalSpecs": [
                    "Type: Simple, Twin, Variable Geometry",
                    "Matériaux: Acier inoxydable, céramique",
                    "Durée de vie: 150 000-250 000 km"
                ],
                "maintenanceTips": [
                    "Éviter les arrêts brutaux après conduite sportive",
                    "Utiliser une huile moteur de qualité supérieure",
                    "Inspecter régulièrement les durites et connexions"
                ],
                "commonIssues": [
                    "Usure des paliers et roulements",
                    "Carbonisation des ailettes",
                    "Défaillance de la wastegate"
                ]
            ]
        ],
        "Démarreur": [
            [
                "title": "Démarreur : Le cœur électrique du véhicule",
                "description": "Le démarreur est un moteur électrique puissant qui lance le moteur à combustion. Il transforme l'énergie de la batterie en mouvement rotatif pour faire démarrer le moteur.",
                "keyPoints": [
                    "Moteur électrique haute puissance (0.8-2.0 kW)",
                    "Engagement automatique avec le volant moteur",
                    "Désengagement automatique après démarrage"
                ],
                "technicalSpecs": [
                    "Tension: 12V ou 24V",
                    "Courant de démarrage: 50-200A",
                    "Type: Classique, à réduction, intégré"
                ],
                "maintenanceTips": [
                    "Vérifier les connexions électriques",
                    "Éviter les démarrages prolongés",
                    "Tester la batterie régulièrement"
                ],
                "commonIssues": [
                    "Bruit de clic sans rotation",
                    "Rotation lente ou absente",
                    "Démarreur qui reste engagé"
                ]
            ],
            [
                "title": "Démarreur : Fonctionnement et diagnostic",
                "description": "Le démarreur convertit l'énergie électrique en énergie mécanique pour lancer le cycle de combustion. Un système complexe mais essentiel pour chaque démarrage.",
                "keyPoints": [
                    "Solenoïde pour engagement du pignon",
                    "Roulement libre pour protection",
                    "Résistance interne minimale"
                ],
                "technicalSpecs": [
                    "Puissance: 0.8-2.0 kW",
                    "Rapport de réduction: 1:10 à 1:20",
                    "Durée de vie: 100 000-150 000 km"
                ],
                "maintenanceTips": [
                    "Inspecter les dents du pignon",
                    "Vérifier l'état de la couronne du volant",
                    "Nettoyer les bornes de connexion"
                ],
                "commonIssues": [
                    "Usure du pignon d'engagement",
                    "Défaillance du solénoïde",
                    "Court-circuit interne"
                ]
            ]
        ],
        "Thermostat": [
            [
                "title": "Thermostat : Régulateur de température intelligent",
                "description": "Le thermostat maintient la température optimale du moteur en contrôlant le flux de liquide de refroidissement. Il s'ouvre et se ferme selon la température pour garantir un fonctionnement efficace.",
                "keyPoints": [
                    "Régulation automatique de la température",
                    "Chauffage rapide du moteur à froid",
                    "Protection contre la surchauffe"
                ],
                "technicalSpecs": [
                    "Température d'ouverture: 80-95°C",
                    "Type: Mécanique (cire), Électronique",
                    "Matériaux: Laiton, acier inoxydable"
                ],
                "maintenanceTips": [
                    "Remplacer tous les 80 000-120 000 km",
                    "Vérifier lors des problèmes de surchauffe",
                    "Tester la température d'ouverture"
                ],
                "commonIssues": [
                    "Thermostat bloqué ouvert (surchauffe)",
                    "Thermostat bloqué fermé (surchauffe)",
                    "Fuite au niveau du joint"
                ]
            ]
        ],
        "Ventilateur": [
            [
                "title": "Ventilateur de radiateur : Refroidissement actif",
                "description": "Le ventilateur force l'air à travers le radiateur pour dissiper la chaleur, essentiel lors des arrêts ou à basse vitesse où le flux d'air naturel est insuffisant.",
                "keyPoints": [
                    "Refroidissement actif du radiateur",
                    "Contrôle électronique par calculateur",
                    "Fonctionnement électrique ou visco-coupleur"
                ],
                "technicalSpecs": [
                    "Diamètre: 20-50 cm",
                    "Vitesse: 1000-3000 tr/min",
                    "Puissance: 100-300W"
                ],
                "maintenanceTips": [
                    "Vérifier le fonctionnement à chaud",
                    "Nettoyer les pales régulièrement",
                    "Inspecter le câblage et les fusibles"
                ],
                "commonIssues": [
                    "Moteur de ventilateur défaillant",
                    "Capteur de température défectueux",
                    "Fusible grillé"
                ]
            ]
        ],
        "Bobine d'allumage": [
            [
                "title": "Bobine d'allumage : Génération d'étincelles haute tension",
                "description": "La bobine d'allumage transforme la basse tension de la batterie (12V) en haute tension (15 000-40 000V) nécessaire pour créer l'étincelle aux bougies d'allumage.",
                "keyPoints": [
                    "Transformation de tension 12V → 40 000V",
                    "Étincelle puissante et fiable",
                    "Synchronisation avec le cycle moteur"
                ],
                "technicalSpecs": [
                    "Tension secondaire: 15 000-40 000V",
                    "Tension primaire: 12V",
                    "Type: Classique, haute performance, sur bougie"
                ],
                "maintenanceTips": [
                    "Vérifier la résistance tous les 2 ans",
                    "Inspecter l'isolation",
                    "Remplacer en cas de ratés d'allumage"
                ],
                "commonIssues": [
                    "Ratés d'allumage",
                    "Perte de puissance",
                    "Court-circuit interne"
                ]
            ]
        ]
    ]
    
    // Générer une fiche éducative pour une pièce
    func generateEducationalSheet(for partName: String) async throws -> EducationalSheet {
        // Vérifier le cache
        if let cached = cache[partName],
           Date().timeIntervalSince(cached.generatedAt) < cacheExpiration {
            return cached
        }
        
        isLoading = true
        defer { isLoading = false }
        
        // Essayer d'abord avec l'API OpenAI si disponible
        if let apiKey = apiKey, !apiKey.isEmpty {
            do {
                let sheet = try await generateWithOpenAI(partName: partName, apiKey: apiKey)
                cache[partName] = sheet
                educationalSheets[partName] = sheet
                return sheet
            } catch {
                print("Erreur API OpenAI: \(error.localizedDescription)")
                // Fallback sur génération locale
            }
        }
        
        // Génération locale avec templates variés
        let sheet = generateLocalEducationalSheet(for: partName)
        cache[partName] = sheet
        educationalSheets[partName] = sheet
        return sheet
    }
    
    // Génération avec OpenAI API
    private func generateWithOpenAI(partName: String, apiKey: String) async throws -> EducationalSheet {
        let prompt = """
        Génère une fiche éducative complète et professionnelle en français pour la pièce automobile suivante: \(partName).
        
        La fiche doit contenir:
        1. Un titre accrocheur et informatif
        2. Une description détaillée (4-6 phrases)
        3. 3-4 points clés importants
        4. 3-4 spécifications techniques
        5. 3-4 conseils de maintenance
        6. 3-4 problèmes courants
        
        Réponds au format JSON:
        {
            "title": "...",
            "description": "...",
            "keyPoints": ["...", "..."],
            "technicalSpecs": ["...", "..."],
            "maintenanceTips": ["...", "..."],
            "commonIssues": ["...", "..."]
        }
        """
        
        let requestBody: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [
                ["role": "system", "content": "Tu es un expert en mécanique automobile. Génère des fiches éducatives précises et professionnelles."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7,
            "max_tokens": 1000
        ]
        
        guard let url = URL(string: apiURL) else {
            throw NSError(domain: "AIRecommendationService", code: 1, userInfo: [NSLocalizedDescriptionKey: "URL invalide"])
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "AIRecommendationService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Erreur API"])
        }
        
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = json?["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw NSError(domain: "AIRecommendationService", code: 3, userInfo: [NSLocalizedDescriptionKey: "Format de réponse invalide"])
        }
        
        // Parser le JSON de la réponse
        let sheetData = try parseAIResponse(content)
        return EducationalSheet(
            partName: partName,
            title: sheetData["title"] as? String ?? "Fiche \(partName)",
            description: sheetData["description"] as? String ?? "",
            keyPoints: sheetData["keyPoints"] as? [String] ?? [],
            technicalSpecs: sheetData["technicalSpecs"] as? [String] ?? [],
            maintenanceTips: sheetData["maintenanceTips"] as? [String] ?? [],
            commonIssues: sheetData["commonIssues"] as? [String] ?? [],
            aiModel: "OpenAI GPT-3.5"
        )
    }
    
    private func parseAIResponse(_ content: String) throws -> [String: Any] {
        // Extraire le JSON de la réponse (peut contenir du markdown)
        let jsonString = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "AIRecommendationService", code: 4, userInfo: [NSLocalizedDescriptionKey: "Impossible de parser la réponse JSON"])
        }
        
        return json
    }
    
    // Génération locale avec templates variés
    private func generateLocalEducationalSheet(for partName: String) -> EducationalSheet {
        // Chercher un template pour cette pièce
        if let templates = educationalTemplates[partName],
           let template = templates.randomElement() {
            return EducationalSheet(
                partName: partName,
                title: template["title"] as? String ?? "Fiche \(partName)",
                description: template["description"] as? String ?? "",
                keyPoints: template["keyPoints"] as? [String] ?? [],
                technicalSpecs: template["technicalSpecs"] as? [String] ?? [],
                maintenanceTips: template["maintenanceTips"] as? [String] ?? [],
                commonIssues: template["commonIssues"] as? [String] ?? [],
                aiModel: "Local Template"
            )
        }
        
        // Template générique si pas de template spécifique
        return EducationalSheet(
            partName: partName,
            title: "Fiche éducative: \(partName)",
            description: "La pièce \(partName) est un composant essentiel du système automobile. Elle joue un rôle crucial dans le bon fonctionnement du véhicule et nécessite un entretien régulier pour garantir sa longévité et ses performances optimales.",
            keyPoints: [
                "Composant essentiel du système",
                "Nécessite un entretien régulier",
                "Impact direct sur les performances"
            ],
            technicalSpecs: [
                "Spécifications techniques disponibles",
                "Conforme aux normes automobiles"
            ],
            maintenanceTips: [
                "Vérifier régulièrement l'état",
                "Suivre les préconisations du constructeur",
                "Remplacer selon les intervalles recommandés"
            ],
            commonIssues: [
                "Usure normale avec le temps",
                "Défaillance possible en cas de négligence"
            ],
            aiModel: "Local Generic"
        )
    }
    
    // Obtenir une fiche existante ou en générer une nouvelle
    func getEducationalSheet(for partName: String) async -> EducationalSheet {
        if let existing = educationalSheets[partName] {
            return existing
        }
        
        do {
            return try await generateEducationalSheet(for: partName)
        } catch {
            return generateLocalEducationalSheet(for: partName)
        }
    }
    
    // Régénérer une fiche (forcer nouvelle génération)
    func regenerateEducationalSheet(for partName: String) async throws -> EducationalSheet {
        cache.removeValue(forKey: partName)
        return try await generateEducationalSheet(for: partName)
    }
}

