//
//  NotificationRowView.swift
//  NurseryConnect
//
//  Purpose: Single notification row with read/unread affordances.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import SwiftUI

struct NotificationRowView: View {
    let notification: AppNotification

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(accentColor.opacity(0.18))
                .frame(width: 34, height: 34)
                .overlay {
                    Image(systemName: notification.type.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(accentColor)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.system(size: 15, weight: notification.isRead ? .semibold : .bold))
                    .foregroundStyle(Color.ncTextPrimary)
                    .lineLimit(2)

                Text(notification.body)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.ncTextSecondary)
                    .lineLimit(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 6) {
                Text(notification.timestamp, style: .relative)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.ncTextTertiary)
                    .lineLimit(1)

                Circle()
                    .fill(Color.blue)
                    .frame(width: 8, height: 8)
                    .opacity(notification.isRead ? 0 : 1)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(notification.isRead ? Color.white : Color.ncPrimary.opacity(0.08))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.ncBorderSubtle, lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var accentColor: Color {
        switch notification.type.accentColorName {
        case "green": return .green
        case "red": return .red
        case "orange": return .orange
        case "pink": return .pink
        case "blue": return .blue
        case "purple": return .purple
        default: return .gray
        }
    }
}
