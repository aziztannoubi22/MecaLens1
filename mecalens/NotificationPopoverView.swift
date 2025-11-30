//
//  NotificationPopoverView.swift
//  mecaLens1
//

import SwiftUI

struct NotificationPopoverView: View {
    @EnvironmentObject var theme: ThemeManager
    let notifications: [NotificationsStore.Note]
    let open: (NotificationsStore.Note) -> Void
    let markAllRead: () -> Void
    let showAll: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Notifications")
                        .font(.headline)
                        .foregroundColor(theme.textPrimary)
                    Text("Aperçu rapide")
                        .font(.caption)
                        .foregroundColor(theme.textSecondary)
                }
                Spacer()
                Button("Tout lire") {
                    markAllRead()
                }
                .font(.caption)
            }
            
            if notifications.isEmpty {
                ContentUnavailableView("Aucune notification",
                                       systemImage: "bell.slash",
                                       description: Text("Vous serez averti dès qu'une nouvelle information arrive."))
                    .foregroundColor(theme.textSecondary)
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(notifications) { note in
                            Button {
                                open(note)
                            } label: {
                                HStack(alignment: .top, spacing: 12) {
                                    Circle()
                                        .fill(note.read ? theme.borderColor : theme.primaryColor)
                                        .frame(width: 10, height: 10)
                                        .padding(.top, 6)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(note.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(theme.textPrimary)
                                            .lineLimit(2)
                                        Text(note.body)
                                            .font(.caption)
                                            .foregroundColor(theme.textSecondary)
                                            .lineLimit(2)
                                        Text(note.date.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption.bold())
                                        .foregroundColor(theme.textSecondary)
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemBackground).opacity(0.7))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: 240)
            }
            
            Button {
                showAll()
            } label: {
                Label("Gérer toutes les notifications", systemImage: "list.bullet.rectangle")
                    .font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.surfaceColor)
                .shadow(color: .black.opacity(0.1), radius: 16, x: 0, y: 8)
        )
    }
}


