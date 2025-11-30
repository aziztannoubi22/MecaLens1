//
//  NewsRowView.swift
//  mecaLens1
//
//  Created by mac01L04 on 24/11/2025.
//

import SwiftUI

struct NewsRowView: View {
    let article: NewsArticle

    var body: some View {
        HStack(spacing: 12) {
            if let img = article.urlToImage, let url = URL(string: img) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFill()
                    default: Color.gray.opacity(0.2)
                    }
                }
                .frame(width: 100, height: 70)
                .cornerRadius(8)
                .clipped()
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 100, height: 70)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(article.title).font(.subheadline).bold().lineLimit(2)
                HStack {
                    if let src = article.sourceName { Text(src).font(.caption2).foregroundColor(.secondary) }
                    Spacer()
                    if let published = article.publishedAt {
                        Text(formatDate(published)).font(.caption2).foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f.localizedString(for: date, relativeTo: Date())
    }
}

