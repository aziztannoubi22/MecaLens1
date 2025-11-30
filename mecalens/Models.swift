//
//  Models.swift
//  mecaLens1
//
//  Models and sample data for Dashboard
//

import SwiftUI
import Foundation

// MARK: - Part Model
struct Part: Identifiable, Codable {
    let id: UUID
    var name: String
    var icon: String
    var date: String
    var category: String?
    
    init(id: UUID = UUID(), name: String, icon: String, date: String, category: String? = nil) {
        self.id = id
        self.name = name
        self.icon = icon
        self.date = date
        self.category = category
    }
}

// MARK: - Quiz Model
struct Quiz: Identifiable, Codable {
    let id: UUID
    var title: String
    var icon: String
    var questionsCount: Int
    
    init(id: UUID = UUID(), title: String, icon: String, questionsCount: Int) {
        self.id = id
        self.title = title
        self.icon = icon
        self.questionsCount = questionsCount
    }
}

// MARK: - Sample Data
let recentParts: [Part] = [
    Part(name: "Alternateur", icon: "bolt.circle.fill", date: "Il y a 2 jours", category: "Moteur"),
    Part(name: "Radiateur", icon: "thermometer", date: "Il y a 5 jours", category: "Refroidissement"),
    Part(name: "Batterie", icon: "battery.100.bolt", date: "Il y a 1 semaine", category: "Électricité"),
    Part(name: "Filtre à huile", icon: "drop.fill", date: "Il y a 2 semaines", category: "Moteur"),
    Part(name: "Pompe à eau", icon: "drop.circle.fill", date: "Il y a 3 semaines", category: "Refroidissement")
]

let recommendedParts: [Part] = [
    Part(name: "Turbo", icon: "wind", date: "Recommandé", category: "Moteur"),
    Part(name: "Démarreur", icon: "power", date: "Recommandé", category: "Électricité"),
    Part(name: "Thermostat", icon: "thermometer.sun.fill", date: "Recommandé", category: "Refroidissement"),
    Part(name: "Ventilateur", icon: "fanblades.fill", date: "Recommandé", category: "Refroidissement"),
    Part(name: "Bobine d'allumage", icon: "sparkles", date: "Recommandé", category: "Électricité")
]

let quizzes: [Quiz] = [
    Quiz(title: "Moteur et transmission", icon: "engine.fill", questionsCount: 10),
    Quiz(title: "Système électrique", icon: "bolt.fill", questionsCount: 10),
    Quiz(title: "Refroidissement", icon: "thermometer", questionsCount: 10),
    Quiz(title: "Freinage", icon: "stop.fill", questionsCount: 10)
]

