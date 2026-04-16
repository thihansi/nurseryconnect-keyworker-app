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
        Image(systemName: notificationCount > 0 ? "bell.fill" : "bell")
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.ncPrimary)
            .frame(width: 30, height: 30)
            .overlay(alignment: .topTrailing) {
                if notificationCount > 0 {
                    ZStack {
                        Circle()
                            .fill(Color.red)
                        Text(badgeText)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.8)
                            .lineLimit(1)
                    }
                    .frame(width: 14, height: 14)
                    .offset(x: 3, y: -2)
                    .accessibilityHidden(true)
                }
            }
            .accessibilityLabel("Notifications")
            .accessibilityValue(notificationCount > 0 ? "\(notificationCount) unread" : "No unread notifications")
    }
}
