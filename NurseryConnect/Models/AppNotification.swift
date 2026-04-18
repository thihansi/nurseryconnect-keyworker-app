//
//  AppNotification.swift
//  NurseryConnect
//
//  Purpose: In-app notification domain models and display metadata.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import Foundation

struct AppNotification: Identifiable, Codable {
    let id: UUID
    let type: NotificationType
    let title: String
    let body: String
    let timestamp: Date
    var isRead: Bool
    let relatedEntityId: String?
    let relatedEntityType: EntityType?
}

enum NotificationType: String, Codable, CaseIterable {
    case incidentApproved
    case incidentRejected
    case incidentSubmitted
    case incidentEscalation
    case diaryAcknowledged
    case parentMessage
    case attendanceAlert
    case managerNote
    case systemAlert

    var icon: String {
        switch self {
        case .incidentApproved: return "checkmark.seal.fill"
        case .incidentRejected: return "xmark.seal.fill"
        case .incidentSubmitted: return "exclamationmark.triangle.fill"
        case .incidentEscalation: return "exclamationmark.triangle.fill"
        case .diaryAcknowledged: return "heart.fill"
        case .parentMessage: return "message.fill"
        case .attendanceAlert: return "clock.badge.exclamationmark.fill"
        case .managerNote: return "note.text"
        case .systemAlert: return "bell.fill"
        }
    }

    var accentColorName: String {
        switch self {
        case .incidentApproved: return "green"
        case .incidentRejected: return "red"
        case .incidentSubmitted: return "orange"
        case .incidentEscalation: return "red"
        case .diaryAcknowledged: return "pink"
        case .parentMessage: return "blue"
        case .attendanceAlert: return "red"
        case .managerNote: return "purple"
        case .systemAlert: return "gray"
        }
    }
}

enum EntityType: String, Codable {
    case child
    case incident
    case diaryEntry
    case attendance
}
