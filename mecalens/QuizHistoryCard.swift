//
//  QuizHistoryCard.swift
//  mecaLens1
//
//  Card view for quiz history items
//

import SwiftUI

// MARK: - Quiz History Card
struct QuizHistoryCard: View {
    @EnvironmentObject var theme: ThemeManager
    let item: QuizHistoryItem
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter
    }
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(theme.accentGradient.opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: item.quizIcon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(theme.primaryColor)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(item.quizTitle)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(theme.successColor)
                        Text("\(item.score)/\(item.totalQuestions)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                    }
                    
                    Text("•")
                        .foregroundColor(theme.textSecondary)
                    
                    Text("\(item.percentage)%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(item.percentage >= 70 ? theme.successColor : item.percentage >= 50 ? theme.warningColor : theme.errorColor)
                }
                
                Text(dateFormatter.string(from: item.date))
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
            }
            
            Spacer()
            
            // Percentage Badge
            ZStack {
                Circle()
                    .fill(item.percentage >= 70 ? theme.successColor.opacity(0.2) : item.percentage >= 50 ? theme.warningColor.opacity(0.2) : theme.errorColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text("\(item.percentage)%")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(item.percentage >= 70 ? theme.successColor : item.percentage >= 50 ? theme.warningColor : theme.errorColor)
            }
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
}

