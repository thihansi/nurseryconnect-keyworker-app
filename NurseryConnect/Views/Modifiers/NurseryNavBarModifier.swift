//
//  NurseryNavBarModifier.swift
//  NurseryConnect
//
//  Purpose: Shared top navigation bar items for root and detail screens.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import SwiftUI

struct NurseryNavBarModifier: ViewModifier {
    let notificationCount: Int
    let keyworkerInitials: String
    let nurseryName: String
    let isRootScreen: Bool
    let onNotificationsTap: () -> Void
    let onProfileTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                if isRootScreen {
                    ToolbarItem(placement: .topBarLeading) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.ncTextSecondary)
                            .frame(width: 28, height: 28)
                            .padding(6)
                            .background {
                                Circle()
                                    .fill(Color.white)
                                    .overlay {
                                        Circle()
                                            .stroke(Color.black.opacity(0.04), lineWidth: 0.8)
                                    }
                            }
                            .accessibilityLabel("More options")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onNotificationsTap) {
                        NotificationsBellView(notificationCount: notificationCount)
                    }
                    .buttonStyle(.plain)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onProfileTap) {
                        KeyworkerAvatarView(initials: keyworkerInitials)
                    }
                    .buttonStyle(.plain)
                }
            }
    }
}

extension View {
    func nurseryNavBar(
        notificationCount: Int,
        initials: String,
        nurseryName: String,
        isRootScreen: Bool = true,
        onNotifications: @escaping () -> Void,
        onProfile: @escaping () -> Void
    ) -> some View {
        modifier(
            NurseryNavBarModifier(
                notificationCount: notificationCount,
                keyworkerInitials: initials,
                nurseryName: nurseryName,
                isRootScreen: isRootScreen,
                onNotificationsTap: onNotifications,
                onProfileTap: onProfile
            )
        )
    }
}
