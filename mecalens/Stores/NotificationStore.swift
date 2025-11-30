//
//  NotificationStore.swift
//  mecaLens1
//
//  Created by mac01L04 on 24/11/2025.
//

import Foundation

@MainActor
final class NotificationsStore: ObservableObject {
    struct Note: Identifiable, Codable {
        let id: UUID
        var title: String
        var body: String
        var url: String?
        var date: Date
        var read: Bool
    }

    @Published private(set) var notifications: [Note] = []

    private let key = "mecalens_notifications_v1"

    init() {
        load()
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Note].self, from: data) {
            notifications = decoded
        } else {
            notifications = []
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(notifications) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(title: String, body: String, url: String? = nil) {
        let note = Note(id: UUID(), title: title, body: body, url: url, date: Date(), read: false)
        notifications.insert(note, at: 0)
        save()
    }

    func markRead(_ id: UUID) {
        if let idx = notifications.firstIndex(where: { $0.id == id }) {
            notifications[idx].read = true
            save()
        }
    }

    func markAllRead() {
        notifications.indices.forEach { notifications[$0].read = true }
        save()
    }

    func unreadCount() -> Int {
        notifications.filter { !$0.read }.count
    }

    func remove(_ id: UUID) {
        notifications.removeAll { $0.id == id }
        save()
    }
}

