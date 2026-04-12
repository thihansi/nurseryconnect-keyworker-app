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
                        Text(nurseryName)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.ncTextSecondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color.ncBackgroundCanvas)
                            )
                            .overlay {
                                Capsule(style: .continuous)
                                    .stroke(Color.ncBorderSubtle, lineWidth: 1)
                            }
                            .accessibilityLabel("Nursery \(nurseryName)")
                    }
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: onNotificationsTap) {
                        NotificationsBellView(notificationCount: notificationCount)
                    }
                    .buttonStyle(.plain)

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
