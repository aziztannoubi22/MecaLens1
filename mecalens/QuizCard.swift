//
//  QuizView.swift
//  mecaLens1
//
//  View to display and answer quiz questions
//

import SwiftUI

// MARK: - Quiz Card
struct QuizCard: View {
    @EnvironmentObject var theme: ThemeManager
    let quiz: Quiz
    @State private var showQuiz = false
    
    var body: some View {
        Button {
            showQuiz = true
        } label: {
            VStack(spacing: 12) {
                // Icon
                ZStack {
                    Circle()
                        .fill(theme.accentGradient.opacity(0.3))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: quiz.icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                }
                
                // Title
                Text(quiz.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                // Question count
                HStack(spacing: 4) {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(theme.textSecondary)
                    Text("\(quiz.questionsCount)")
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                }
            }
            .frame(width: 140)
            .padding(15)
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

struct QuizView: View {
    @EnvironmentObject var theme: ThemeManager
    @ObservedObject private var languageManager = LanguageManager.shared
    @Environment(\.dismiss) var dismiss
    
    let quizTopic: String
    let quizIcon: String
    let numberOfQuestions: Int
    
    @State private var quizData: QuizData?
    @StateObject private var historyManager = QuizHistoryManager.shared
    @State private var currentQuestionIndex = 0
    @State private var selectedAnswer: Int? = nil
    @State private var score = 0
    @State private var showResult = false
    @State private var isLoading = true
    @State private var answeredQuestions: Set<Int> = []
    private let quizService = QuizService.shared
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: theme.textPrimary))
                        .scaleEffect(1.5)
                    Text("Génération du quiz...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                }
            } else if let quiz = quizData {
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
                        
                        VStack(spacing: 4) {
                            Text(quiz.title)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(theme.textPrimary)
                            
                            Text("Question \(currentQuestionIndex + 1)/\(quiz.questions.count)")
                                .font(.system(size: 14))
                                .foregroundColor(theme.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 15)
                    .background(theme.surfaceColor.opacity(0.3))
                    
                    // Progress Bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(theme.surfaceColor.opacity(0.3))
                                .frame(height: 6)
                            
                            Rectangle()
                                .fill(theme.primaryColor)
                                .frame(width: geometry.size.width * CGFloat(currentQuestionIndex + 1) / CGFloat(quiz.questions.count), height: 6)
                        }
                    }
                    .frame(height: 6)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    
                    // Question and Answers
                    ScrollView {
                        VStack(spacing: 25) {
                            if currentQuestionIndex < quiz.questions.count {
                                let question = quiz.questions[currentQuestionIndex]
                                
                                // Question
                                VStack(alignment: .leading, spacing: 15) {
                                    HStack {
                                        Image(systemName: quizIcon)
                                            .font(.system(size: 30))
                                            .foregroundColor(theme.primaryColor)
                                        
                                        Text(question.question)
                                            .font(.system(size: 22, weight: .bold))
                                            .foregroundColor(theme.textPrimary)
                                    }
                                    .padding(20)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(theme.cardColor)
                                    .cornerRadius(15)
                                    .shadow(color: theme.shadowColor, radius: 8, x: 0, y: 4)
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                
                                // Answer Options
                                VStack(spacing: 15) {
                                    ForEach(0..<question.options.count, id: \.self) { index in
                                        Button {
                                            if !answeredQuestions.contains(currentQuestionIndex) {
                                                selectedAnswer = index
                                                if index == question.correctAnswer {
                                                    score += 1
                                                }
                                                answeredQuestions.insert(currentQuestionIndex)
                                                
                                                // Auto advance after 1 second
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                                    nextQuestion()
                                                }
                                            }
                                        } label: {
                                            HStack {
                                                Text(question.options[index])
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(theme.textPrimary)
                                                    .multilineTextAlignment(.leading)
                                                
                                                Spacer()
                                                
                                                if let selected = selectedAnswer, selected == index {
                                                    Image(systemName: index == question.correctAnswer ? "checkmark.circle.fill" : "xmark.circle.fill")
                                                        .foregroundColor(index == question.correctAnswer ? theme.successColor : theme.errorColor)
                                                        .font(.system(size: 24))
                                                }
                                            }
                                            .padding(20)
                                            .background(
                                                selectedAnswer == index ?
                                                (index == question.correctAnswer ? theme.successColor.opacity(0.2) : theme.errorColor.opacity(0.2)) :
                                                theme.surfaceColor
                                            )
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(
                                                        selectedAnswer == index ?
                                                        (index == question.correctAnswer ? theme.successColor : theme.errorColor) :
                                                        theme.borderColor,
                                                        lineWidth: selectedAnswer == index ? 2 : 1
                                                    )
                                            )
                                        }
                                        .disabled(answeredQuestions.contains(currentQuestionIndex))
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 20)
                                
                                // Next Button
                                if answeredQuestions.contains(currentQuestionIndex) {
                                    Button {
                                        nextQuestion()
                                    } label: {
                                        HStack {
                                            Text(currentQuestionIndex < quiz.questions.count - 1 ? "Question suivante" : "Voir les résultats")
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(.white)
                                            
                                            Image(systemName: "arrow.right")
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(theme.accentGradient)
                                        .cornerRadius(15)
                                        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.top, 10)
                                }
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(theme.errorColor)
                    
                    Text("Erreur lors du chargement du quiz")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                    
                    Button {
                        dismiss()
                    } label: {
                        Text("Retour")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(theme.primaryColor)
                            .cornerRadius(10)
                    }
                }
            }
        }
        .sheet(isPresented: $showResult) {
            QuizResultView(
                score: score,
                totalQuestions: quizData?.questions.count ?? 0,
                quizTitle: quizData?.title ?? "",
                quizIcon: quizIcon,
                onDismiss: {
                    // Save to history
                    if let quiz = quizData {
                        let historyItem = QuizHistoryItem(
                            quizTitle: quiz.title,
                            quizIcon: quizIcon,
                            score: score,
                            totalQuestions: quiz.questions.count
                        )
                        historyManager.addQuizResult(historyItem)
                    }
                    dismiss()
                }
            )
            .environmentObject(theme)
        }
        .task {
            await loadQuiz()
        }
    }
    
    private func loadQuiz() async {
        isLoading = true
        do {
            let data = try await quizService.generateQuiz(for: quizTopic, numberOfQuestions: numberOfQuestions)
            await MainActor.run {
                quizData = data
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func nextQuestion() {
        guard let quiz = quizData else { return }
        
        if currentQuestionIndex < quiz.questions.count - 1 {
            currentQuestionIndex += 1
            selectedAnswer = nil
        } else {
            showResult = true
        }
    }
}

// MARK: - Quiz Result View
struct QuizResultView: View {
    @EnvironmentObject var theme: ThemeManager
    let score: Int
    let totalQuestions: Int
    let quizTitle: String
    let quizIcon: String
    let onDismiss: () -> Void
    
    var percentage: Int {
        guard totalQuestions > 0 else { return 0 }
        return Int((Double(score) / Double(totalQuestions)) * 100)
    }
    
    var body: some View {
        ZStack {
            theme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Icon
                ZStack {
                    Circle()
                        .fill(theme.successColor.opacity(0.2))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: percentage >= 70 ? "trophy.fill" : percentage >= 50 ? "star.fill" : "book.fill")
                        .font(.system(size: 60))
                        .foregroundColor(percentage >= 70 ? theme.warningColor : percentage >= 50 ? theme.primaryColor : theme.textSecondary)
                }
                
                // Score
                VStack(spacing: 10) {
                    Text("\(score)/\(totalQuestions)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    
                    Text("\(percentage)%")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(theme.primaryColor)
                    
                    Text(percentage >= 70 ? "Excellent !" : percentage >= 50 ? "Bien joué !" : "Continuez à apprendre !")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                }
                
                // Message
                Text(quizTitle)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                Spacer()
                
                // Close Button
                Button {
                    onDismiss()
                } label: {
                    Text("Terminer")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(theme.accentGradient)
                        .cornerRadius(15)
                        .shadow(color: theme.shadowColor, radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .padding(.top, 50)
        }
    }
}

