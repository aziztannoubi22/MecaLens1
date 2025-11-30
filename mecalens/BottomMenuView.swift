//
//  BottomMenuView.swift
//  mecaLens1
//

import SwiftUI

struct BottomMenuView: View {
    @Binding var selectedTab: DashboardView.TabItem
    @Binding var showChatbot: Bool
    @EnvironmentObject var theme: ThemeManager
    
    var body: some View {
        HStack(spacing: 12) {
            tabButton(icon: "house.fill", label: "Accueil", tab: .home)
            tabButton(icon: "books.vertical.fill", label: "Bibliothèque", tab: .biblio)
            voiceButton
            tabButton(icon: "gearshape.fill", label: "Réglages", tab: .settings)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
    }
    
    private func tabButton(icon: String, label: String, tab: DashboardView.TabItem) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                Text(label)
                    .font(.caption2)
            }
            .foregroundColor(selectedTab == tab ? theme.primaryColor : theme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selectedTab == tab ? theme.primaryColor.opacity(0.12) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var voiceButton: some View {
        Button {
            showChatbot = true
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(LinearGradient(colors: [theme.primaryColor, theme.accentColor], startPoint: .top, endPoint: .bottom))
                Text("Assistant vocal")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(theme.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Assistant vocal")
    }
}


