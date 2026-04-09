//
//  CollapsingChildHeader.swift
//  NurseryConnect
//
//  Purpose: Child hero header that collapses as content scrolls.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - ScrollOffsetKey

/// Preference key used for tracking vertical scroll offset.
struct ScrollOffsetKey: PreferenceKey {
    /// Default offset value.
    static var defaultValue: CGFloat = 0

    /// Reduces preference values from descendant views.
    /// - Parameters:
    ///   - value: Current aggregate value.
    ///   - nextValue: Next emitted value.
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - ScrollOffsetReaderView

/// Invisible offset reader pinned to the top of the diary scroll content.
struct ScrollOffsetReaderView: View {
    /// View body.
    var body: some View {
        GeometryReader { geo in
            Color.clear
                .preference(key: ScrollOffsetKey.self, value: geo.frame(in: .named("scroll")).minY)
        }
        .frame(height: 0)
    }
}

// MARK: - CollapsingChildHeaderView

/// Glass header that transitions between expanded and compact layouts.
struct CollapsingChildHeaderView: View {
    /// Current child profile.
    let child: Child
    /// Active scroll offset from preference propagation.
    let scrollOffset: CGFloat

    /// Whether the header should render in compact mode.
    private var collapsed: Bool {
        scrollOffset < -60
    }

    /// Main header body.
    var body: some View {
        HStack(spacing: 12) {
            ChildAvatarView(name: child.preferredName, colorHex: child.profileColorHex, size: collapsed ? 32 : 72)
            if collapsed {
                compactContent
            } else {
                expandedContent
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        }
        .animation(.easeInOut(duration: 0.25), value: collapsed)
    }

    /// Expanded header content.
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(child.fullName)
                .font(.title2.bold())
            Text(child.preferredName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    RoomBadgeView(roomName: child.roomName)
                    if !child.hasPhotographyConsent {
                        NoPhotoBadgeView()
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    RoomBadgeView(roomName: child.roomName)
                    if !child.hasPhotographyConsent {
                        NoPhotoBadgeView()
                    }
                }
            }
        }
    }

    /// Compact header content.
    private var compactContent: some View {
        HStack(spacing: 8) {
            Text(child.preferredName)
                .font(.headline)
            Spacer(minLength: 0)
            RoomBadgeView(roomName: child.roomName)
        }
    }
}

// MARK: - RoomBadgeView

/// Capsule badge for the room assignment.
private struct RoomBadgeView: View {
    /// Room display name.
    let roomName: String

    /// Body content.
    var body: some View {
        Text(roomName)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.primaryTeal.opacity(0.18), in: Capsule())
            .foregroundStyle(Color.primaryTeal)
    }
}

// MARK: - NoPhotoBadgeView

/// Capsule badge shown when photography consent is not available.
private struct NoPhotoBadgeView: View {
    /// Body content.
    var body: some View {
        Label("No Photo", systemImage: "camera.fill")
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.red.opacity(0.18), in: Capsule())
            .foregroundStyle(Color.red)
    }
}
