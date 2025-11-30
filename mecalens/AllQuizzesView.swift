//
//  AllQuizzesView.swift
//  mecaLens1
//
//  View to display all quizzes
//

import SwiftUI

struct AllQuizzesView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    let allQuizzes: [Quiz] = quizzes + [
        Quiz(title: "Système de refroidissement", icon: "thermometer", questionsCount: 15),
        Quiz(title: "Transmission manuelle", icon: "gearshape.2.fill", questionsCount: 15),
        Quiz(title: "Système électrique avancé", icon: "bolt.circle.fill", questionsCount: 15),
        Quiz(title: "Diagnostic moteur", icon: "wrench.and.screwdriver.fill", questionsCount: 15),
        Quiz(title: "Carrosserie et peinture", icon: "paintbrush.fill", questionsCount: 15),
        Quiz(title: "Climatisation", icon: "snowflake", questionsCount: 15)
    ]
    
    var filteredQuizzes: [Quiz] {
        if searchText.isEmpty {
            return allQuizzes
        } else {
            return allQuizzes.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(theme.textPrimary)
                            .shadow(color: theme.shadowColor, radius: 3)
                    }
                    
                    Spacer()
                    
                    Text("Tous les quiz")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .shadow(color: theme.shadowColor, radius: 2)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 15)
                .background(theme.surfaceColor.opacity(0.3))
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(theme.textSecondary)
                        .padding(.leading, 12)
                    
                    TextField("Rechercher un quiz...", text: $searchText)
                        .foregroundColor(theme.textPrimary)
                        .font(.system(size: 15))
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(theme.textSecondary)
                        }
                        .padding(.trailing, 8)
                    }
                }
                .frame(height: 44)
                .background(theme.surfaceColor)
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .padding(.vertical, 15)
                .shadow(color: theme.shadowColor, radius: 5, x: 0, y: 2)
                
                // Quizzes List
                ScrollView {
                    LazyVStack(spacing: 15) {
                        ForEach(filteredQuizzes, id: \.id) { quiz in
                            AllQuizCard(quiz: quiz)
                                .environmentObject(theme)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 15)
                }
            }
        }
    }
}

// MARK: - All Quiz Card
struct AllQuizCard: View {
    @EnvironmentObject var theme: ThemeManager
    let quiz: Quiz
    @State private var showQuiz = false
    
    var body: some View {
        Button {
            showQuiz = true
        } label: {
            HStack(spacing: 15) {
                // Icon
                ZStack {
                    Circle()
                        .fill(theme.accentGradient.opacity(0.3))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: quiz.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(quiz.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                        Text("\(quiz.questionsCount) questions")
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
            }
            .padding(20)
            .background(theme.cardColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(theme.borderColor, lineWidth: 1)
            )
            .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
        .fullScreenCover(isPresented: $showQuiz) {
            QuizView(quizTopic: quiz.title, quizIcon: quiz.icon, numberOfQuestions: quiz.questionsCount)
                .environmentObject(theme)
        }
    }
}

