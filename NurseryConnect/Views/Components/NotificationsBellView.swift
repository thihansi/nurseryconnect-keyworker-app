//
//  NotificationsBellView.swift
//  NurseryConnect
//
//  Purpose: Navigation-bar bell icon with unread notification badge.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import SwiftUI

struct NotificationsBellView: View {
    let notificationCount: Int

    private var badgeText: String {
        notificationCount > 9 ? "9+" : "\(notificationCount)"
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: notificationCount > 0 ? "bell.fill" : "bell")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.ncPrimary)
                .frame(width: 32, height: 32, alignment: .center)

            if notificationCount > 0 {
                ZStack {
                    Circle()
                        .fill(Color.red)
                        .shadow(color: Color.red.opacity(0.4), radius: 3, x: 0, y: 1)
                    Text(badgeText)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                        .padding(1)
                }
                .frame(width: 15, height: 15)
                .offset(x: 2, y: 0)
                .accessibilityHidden(true)
            }
        }
        .frame(width: 34, height: 34, alignment: .center)
        .accessibilityLabel("Notifications")
        .accessibilityValue(notificationCount > 0 ? "\(notificationCount) unread" : "No unread notifications")
    }
}
