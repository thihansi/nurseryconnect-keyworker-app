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
            .overlay(alignment: .topTrailing) {
                if notificationCount > 0 {
                    ZStack {
                        Circle()
                            .fill(Color.red)
                        Text(badgeText)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.8)
                            .lineLimit(1)
                    }
                    .frame(width: 16, height: 16)
                    .offset(x: 7, y: -6)
                    .accessibilityHidden(true)
                }
            }
            .accessibilityLabel("Notifications")
            .accessibilityValue(notificationCount > 0 ? "\(notificationCount) unread" : "No unread notifications")
    }
}
