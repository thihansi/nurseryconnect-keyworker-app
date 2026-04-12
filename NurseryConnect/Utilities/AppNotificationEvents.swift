//
//  AppNotificationEvents.swift
//  NurseryConnect
//
//  Purpose: NotificationCenter events used to bridge app-domain notification triggers.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import Foundation

enum AppNotificationEventKeys {
    static let id = "id"
    static let type = "type"
    static let title = "title"
    static let body = "body"
    static let relatedEntityId = "relatedEntityId"
    static let relatedEntityType = "relatedEntityType"
}

extension Notification.Name {
    static let appNotificationCreate = Notification.Name("app.notification.create")
}

enum AppNotificationEvents {
    static func post(
        type: NotificationType,
        title: String,
        body: String,
        relatedEntityId: String? = nil,
        relatedEntityType: EntityType? = nil
    ) {
        NotificationCenter.default.post(
            name: .appNotificationCreate,
            object: nil,
            userInfo: [
                AppNotificationEventKeys.id: UUID(),
                AppNotificationEventKeys.type: type.rawValue,
                AppNotificationEventKeys.title: title,
                AppNotificationEventKeys.body: body,
                AppNotificationEventKeys.relatedEntityId: relatedEntityId as Any,
                AppNotificationEventKeys.relatedEntityType: relatedEntityType?.rawValue as Any
            ]
        )
    }
}
