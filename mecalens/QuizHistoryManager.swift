//
//  QuizHistoryManager.swift
//  mecaLens1
//
//  Manager for quiz history
//

import Foundation

struct QuizHistoryItem: Identifiable, Codable {
    let id = UUID()
    let quizTitle: String
    let quizIcon: String
    let score: Int
    let totalQuestions: Int
    let date: Date
    let percentage: Int
    
    init(quizTitle: String, quizIcon: String, score: Int, totalQuestions: Int) {
        self.quizTitle = quizTitle
        self.quizIcon = quizIcon
        self.score = score
        self.totalQuestions = totalQuestions
        self.date = Date()
        self.percentage = totalQuestions > 0 ? Int((Double(score) / Double(totalQuestions)) * 100) : 0
    }
}

class QuizHistoryManager: ObservableObject {
    static let shared = QuizHistoryManager()
    
    @Published var historyItems: [QuizHistoryItem] = []
    
    private let historyKey = "quizHistory"
    
    private init() {
        loadHistory()
    }
    
    func addQuizResult(_ item: QuizHistoryItem) {
        historyItems.insert(item, at: 0) // Add to beginning
        saveHistory()
    }
    
    func clearHistory() {
        historyItems.removeAll()
        saveHistory()
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(historyItems) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
    }
    
    func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([QuizHistoryItem].self, from: data) {
            historyItems = decoded
        }
    }
}

