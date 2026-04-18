//
//  NotificationSimulator.swift
//  NurseryConnect
//
//  Purpose: DEBUG-only helper to generate test notifications.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

#if DEBUG
import SwiftUI

struct NotificationSimulatorMenu: View {
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel

    var body: some View {
        Menu {
            ForEach(NotificationType.allCases, id: \.self) { type in
                Button("Add \(label(for: type))") {
                    notificationsViewModel.addNotification(
                        AppNotification(
                            id: UUID(),
                            type: type,
                            title: label(for: type),
                            body: "Simulated notification for UI testing.",
                            timestamp: Date(),
                            isRead: false,
                            relatedEntityId: nil,
                            relatedEntityType: nil
                        )
                    )
                }
            }
        } label: {
            Image(systemName: "ladybug.fill")
                .foregroundStyle(Color.ncTextTertiary)
        }
    }

    private func label(for type: NotificationType) -> String {
        switch type {
        case .incidentApproved: return "Incident approved"
        case .incidentRejected: return "Incident rejected"
        case .incidentSubmitted: return "Incident submitted"
        case .incidentEscalation: return "Incident escalation"
        case .diaryAcknowledged: return "Diary acknowledged"
        case .parentMessage: return "Parent message"
        case .attendanceAlert: return "Attendance alert"
        case .managerNote: return "Manager note"
        case .systemAlert: return "System alert"
        }
    }
}
#endif
