//
//  TagView.swift
//  MecaLens
//

import SwiftUI

struct TagView: View {
    let text: String

    var body: some View {
        Text(LocalizedStringKey(text))
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.accentColor.opacity(0.15)))
            .foregroundStyle(.accent)
    }
}

struct NewBadgeView: View {
    var body: some View {
        Text(LocalizedStringKey("badge_new"))
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.red.opacity(0.8)))
            .foregroundStyle(.white)
            .accessibilityLabel("Nouveau")
    }
}

