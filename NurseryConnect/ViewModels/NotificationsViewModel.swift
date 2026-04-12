//
//  NotificationsViewModel.swift
//  NurseryConnect
//
//  Purpose: Stores, persists, and mutates in-app notifications.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import Foundation

@MainActor
final class NotificationsViewModel: ObservableObject {
    @Published var notifications: [AppNotification] = [] {
        didSet {
            unreadCount = notifications.filter { !$0.isRead }.count
            save()
        }
    }
    @Published private(set) var unreadCount: Int = 0

    private let storageKey = "app.notifications.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init() {
        load()
    }

    func markAsRead(id: UUID) {
        guard let index = notifications.firstIndex(where: { $0.id == id }) else { return }
        guard notifications[index].isRead == false else { return }
        notifications[index].isRead = true
    }

    func markAllAsRead() {
        var didChange = false
        for index in notifications.indices where notifications[index].isRead == false {
            notifications[index].isRead = true
            didChange = true
        }
        if didChange == false {
            return
        }
    }

    func deleteNotification(id: UUID) {
        notifications.removeAll { $0.id == id }
    }

    func addNotification(_ notification: AppNotification) {
        notifications.insert(notification, at: 0)
        notifications.sort { $0.timestamp > $1.timestamp }
    }

    private func save() {
        do {
            let data = try encoder.encode(notifications)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            return
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            notifications = []
            return
        }
        do {
            notifications = try decoder.decode([AppNotification].self, from: data)
        } catch {
            notifications = []
        }
        unreadCount = notifications.filter { !$0.isRead }.count
    }
}
