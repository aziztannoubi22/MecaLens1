//
//  QuizService.swift
//  mecaLens1
//
//  Service for generating quizzes using AI
//

import Foundation

class QuizService: ObservableObject {
    static let shared = QuizService()
    
    // IMPORTANT: Replace with your actual OpenAI API key
    private let apiKey = "YOUR_OPENAI_API_KEY_HERE"
    private let apiURL = "https://api.openai.com/v1/chat/completions"
    
    private init() {}
    
    // Generate quiz questions for a specific topic
    func generateQuiz(for topic: String, numberOfQuestions: Int = 15) async throws -> QuizData {
        guard apiKey != "YOUR_OPENAI_API_KEY_HERE" else {
            // Fallback quiz if API key is not set
            return generateFallbackQuiz(for: topic, numberOfQuestions: numberOfQuestions)
        }
        
        guard let url = URL(string: apiURL) else {
            throw QuizError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let systemPrompt = """
        Tu es un expert en mécanique automobile. Génère un quiz de EXACTEMENT \(numberOfQuestions) questions sur le thème "\(topic)".
        Chaque question doit avoir 4 options de réponse (A, B, C, D) et une seule bonne réponse.
        Format de réponse JSON strict:
        {
            "title": "Titre du quiz",
            "questions": [
                {
                    "question": "Texte de la question",
                    "options": ["Option A", "Option B", "Option C", "Option D"],
                    "correctAnswer": 0
                }
            ]
        }
        IMPORTANT: Génère EXACTEMENT \(numberOfQuestions) questions, pas plus, pas moins.
        Réponds UNIQUEMENT avec le JSON, sans texte supplémentaire.
        """
        
        let requestBody: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": "Génère un quiz sur \(topic) avec \(numberOfQuestions) questions."]
            ],
            "max_tokens": 2000,
            "temperature": 0.7
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw QuizError.apiError
        }
        
        let decoder = JSONDecoder()
        let apiResponse = try decoder.decode(OpenAIQuizResponse.self, from: data)
        
        guard let content = apiResponse.choices.first?.message.content else {
            throw QuizError.invalidResponse
        }
        
        // Parse JSON from content
        if let jsonData = content.data(using: .utf8),
           let quizData = try? decoder.decode(QuizData.self, from: jsonData) {
            return quizData
        } else {
            // If parsing fails, return fallback
            return generateFallbackQuiz(for: topic, numberOfQuestions: numberOfQuestions)
        }
    }
    
    private func generateFallbackQuiz(for topic: String, numberOfQuestions: Int) -> QuizData {
        let questions: [QuizQuestion]
        
        switch topic.lowercased() {
        case let t where t.contains("moteur") || t.contains("engine"):
            questions = [
                QuizQuestion(
                    question: "Quelle est la fonction principale du moteur dans un véhicule?",
                    options: [
                        "Convertir l'énergie thermique en énergie mécanique",
                        "Stocker l'énergie électrique",
                        "Refroidir le système",
                        "Transmettre la puissance aux roues"
                    ],
                    correctAnswer: 0
                ),
                QuizQuestion(
                    question: "Qu'est-ce que le vilebrequin?",
                    options: [
                        "Une pièce qui refroidit le moteur",
                        "Un arbre qui transforme le mouvement linéaire en rotation",
                        "Un filtre à air",
                        "Un système d'allumage"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Quelle est la fonction des pistons?",
                    options: [
                        "Refroidir le moteur",
                        "Compresser le mélange air-carburant et transmettre la force",
                        "Filtrer l'huile",
                        "Générer de l'électricité"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce que la culasse?",
                    options: [
                        "La partie supérieure du moteur qui ferme les cylindres",
                        "Un filtre à carburant",
                        "Un système de freinage",
                        "Une pompe à eau"
                    ],
                    correctAnswer: 0
                ),
                QuizQuestion(
                    question: "Quelle est la fonction de la courroie de distribution?",
                    options: [
                        "Transmettre la puissance aux roues",
                        "Synchroniser la rotation du vilebrequin et de l'arbre à cames",
                        "Refroidir le moteur",
                        "Filtrer l'air"
                    ],
                    correctAnswer: 1
                )
            ]
        case let t where t.contains("frein") || t.contains("brake"):
            questions = [
                QuizQuestion(
                    question: "Quelle est la fonction principale du système de freinage?",
                    options: [
                        "Accélérer le véhicule",
                        "Ralentir ou arrêter le véhicule en toute sécurité",
                        "Refroidir le moteur",
                        "Générer de l'électricité"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce qu'une plaquette de frein?",
                    options: [
                        "Un disque métallique",
                        "Un composant qui frotte contre le disque pour ralentir",
                        "Un système hydraulique",
                        "Un capteur de vitesse"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Quelle est la fonction du liquide de frein?",
                    options: [
                        "Refroidir les freins",
                        "Transmettre la pression du maître-cylindre aux étriers",
                        "Lubrifier les plaquettes",
                        "Nettoyer les disques"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce qu'un étrier de frein?",
                    options: [
                        "Un disque de frein",
                        "Un composant qui serre les plaquettes contre le disque",
                        "Un réservoir de liquide",
                        "Un capteur ABS"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Quand faut-il remplacer les plaquettes de frein?",
                    options: [
                        "Tous les 10 000 km",
                        "Quand l'épaisseur est inférieure à 3-4 mm",
                        "Tous les ans",
                        "Jamais, elles sont éternelles"
                    ],
                    correctAnswer: 1
                )
            ]
        case let t where t.contains("électr") || t.contains("electr"):
            questions = [
                QuizQuestion(
                    question: "Quelle est la fonction de la batterie dans un véhicule?",
                    options: [
                        "Refroidir le moteur",
                        "Fournir l'énergie électrique pour démarrer et alimenter les systèmes",
                        "Transmettre la puissance",
                        "Filtrer l'air"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce qu'un alternateur?",
                    options: [
                        "Un moteur électrique",
                        "Un générateur qui recharge la batterie et alimente les systèmes",
                        "Un filtre à air",
                        "Un système de freinage"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Quelle est la tension standard d'une batterie de voiture?",
                    options: [
                        "6 volts",
                        "12 volts",
                        "24 volts",
                        "48 volts"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce qu'un fusible?",
                    options: [
                        "Un composant qui protège les circuits électriques en cas de surcharge",
                        "Un fil électrique",
                        "Un interrupteur",
                        "Une batterie"
                    ],
                    correctAnswer: 0
                ),
                QuizQuestion(
                    question: "Quelle est la fonction du démarreur?",
                    options: [
                        "Recharger la batterie",
                        "Faire tourner le moteur pour le démarrer",
                        "Alimenter les phares",
                        "Refroidir le système"
                    ],
                    correctAnswer: 1
                )
            ]
        default:
            questions = [
                QuizQuestion(
                    question: "Quelle est la fonction principale d'un radiateur?",
                    options: [
                        "Chauffer l'habitacle",
                        "Refroidir le liquide de refroidissement du moteur",
                        "Filtrer l'air",
                        "Générer de l'électricité"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce qu'un filtre à air?",
                    options: [
                        "Un composant qui nettoie l'air avant qu'il n'entre dans le moteur",
                        "Un système de freinage",
                        "Une batterie",
                        "Un alternateur"
                    ],
                    correctAnswer: 0
                ),
                QuizQuestion(
                    question: "Quelle est la fonction de la transmission?",
                    options: [
                        "Refroidir le moteur",
                        "Transmettre la puissance du moteur aux roues",
                        "Filtrer l'huile",
                        "Générer de l'électricité"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Qu'est-ce qu'un amortisseur?",
                    options: [
                        "Un système de freinage",
                        "Un composant qui absorbe les chocs et vibrations",
                        "Un filtre à air",
                        "Une batterie"
                    ],
                    correctAnswer: 1
                ),
                QuizQuestion(
                    question: "Quelle est la fonction de l'huile moteur?",
                    options: [
                        "Refroidir le moteur",
                        "Lubrifier, nettoyer et protéger les pièces du moteur",
                        "Alimenter le système électrique",
                        "Filtrer l'air"
                    ],
                    correctAnswer: 1
                )
            ]
        }
        
        // Ensure we have enough questions, repeat if necessary
        var finalQuestions = questions
        while finalQuestions.count < numberOfQuestions {
            finalQuestions.append(contentsOf: questions)
        }
        
        return QuizData(
            title: "Quiz sur \(topic)",
            questions: Array(finalQuestions.prefix(numberOfQuestions))
        )
    }
}

// MARK: - Models
struct QuizData: Codable {
    let title: String
    let questions: [QuizQuestion]
}

struct QuizQuestion: Codable, Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctAnswer: Int
    
    enum CodingKeys: String, CodingKey {
        case question, options, correctAnswer
    }
}

enum QuizError: Error {
    case invalidURL
    case apiError
    case invalidResponse
}

struct OpenAIQuizResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
        
        struct Message: Codable {
            let content: String
        }
    }
}

