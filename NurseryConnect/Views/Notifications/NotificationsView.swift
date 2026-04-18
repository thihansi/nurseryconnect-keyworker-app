//
//  NotificationsView.swift
//  NurseryConnect
//
//  Purpose: In-app notifications inbox grouped by recency.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import SwiftUI

struct NotificationsView: View {
    @Binding var selectedRootTab: Int
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @State private var selectedIncidentId: UUID?

    var body: some View {
        List {
            if notificationsViewModel.notifications.isEmpty {
                emptyState
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                groupSection(title: "TODAY", items: todayNotifications)
                groupSection(title: "EARLIER THIS WEEK", items: thisWeekNotifications)
                groupSection(title: "OLDER", items: olderNotifications)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.ncBackgroundCanvas)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if notificationsViewModel.unreadCount > 0 {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Mark All Read") {
                        notificationsViewModel.markAllAsRead()
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.ncPrimary)
                }
            }
#if DEBUG
            ToolbarItem(placement: .topBarTrailing) {
                NotificationSimulatorMenu()
            }
#endif
        }
        .navigationDestination(item: $selectedIncidentId) { incidentId in
            IncidentDetailView(
                reportId: incidentId,
                selectedRootTab: $selectedRootTab,
                hideFloatingTabBar: .constant(false)
            )
        }
    }

    @ViewBuilder
    private func groupSection(title: String, items: [AppNotification]) -> some View {
        if items.isEmpty == false {
            Section(title) {
                ForEach(items) { notification in
                    NotificationRowView(notification: notification)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .onTapGesture {
                            notificationsViewModel.markAsRead(id: notification.id)
                            handleTap(for: notification)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                notificationsViewModel.deleteNotification(id: notification.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 24)
            Image(systemName: "bell")
                .font(.system(size: 42, weight: .medium))
                .foregroundStyle(Color.ncTextTertiary)
            Text("You're all caught up!")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.ncTextPrimary)
            Text("Notifications about incidents, diary entries, and parent messages will appear here")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.ncTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            Spacer(minLength: 24)
        }
        .frame(maxWidth: .infinity)
    }

    private var todayNotifications: [AppNotification] {
        let calendar = Calendar.current
        return notificationsViewModel.notifications.filter { calendar.isDateInToday($0.timestamp) }
    }

    private var thisWeekNotifications: [AppNotification] {
        let calendar = Calendar.current
        return notificationsViewModel.notifications.filter { notification in
            guard calendar.isDate(notification.timestamp, equalTo: Date(), toGranularity: .weekOfYear) else {
                return false
            }
            return !calendar.isDateInToday(notification.timestamp)
        }
    }

    private var olderNotifications: [AppNotification] {
        let calendar = Calendar.current
        return notificationsViewModel.notifications.filter {
            !calendar.isDate($0.timestamp, equalTo: Date(), toGranularity: .weekOfYear)
        }
    }

    private func handleTap(for notification: AppNotification) {
        switch notification.relatedEntityType {
        case .incident:
            if
                let idString = notification.relatedEntityId,
                let incidentId = UUID(uuidString: idString) {
                selectedIncidentId = incidentId
            } else {
                selectedRootTab = 1
                dismiss()
            }
        case .child, .diaryEntry, .attendance:
            selectedRootTab = 0
            dismiss()
        case .none:
            if notification.type == .systemAlert || notification.type == .managerNote {
                selectedRootTab = 2
                dismiss()
            }
        }
    }
}
