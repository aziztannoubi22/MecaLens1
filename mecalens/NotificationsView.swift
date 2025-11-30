//
//  NotificationsView.swift
//  mecaLens1
//
//  Created by mac01L04 on 24/11/2025.
//

import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject var notifStore: NotificationsStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                if notifStore.notifications.isEmpty {
                    Text("Aucune notification").foregroundColor(.secondary)
                } else {
                    ForEach(notifStore.notifications) { note in
                        Button {
                            if let urlStr = note.url, let url = URL(string: urlStr) {
                                UIApplication.shared.open(url)
                            } else {
                                notifStore.markRead(note.id)
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(note.title).bold()
                                    Text(note.body).font(.caption).foregroundColor(.secondary).lineLimit(2)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text(relativeDate(note.date)).font(.caption2).foregroundColor(.gray)
                                    if !note.read { Circle().fill(Color.red).frame(width: 10, height: 10) }
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .onDelete { idxs in
                        idxs.forEach { i in
                            let id = notifStore.notifications[i].id
                            notifStore.remove(id)
                        }
                    }
                }
            }
            .navigationTitle("Notifications")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fermer") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tout lu") { notifStore.markAllRead() }
                }
            }
        }
    }

    private func relativeDate(_ d: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f.localizedString(for: d, relativeTo: Date())
    }
}

