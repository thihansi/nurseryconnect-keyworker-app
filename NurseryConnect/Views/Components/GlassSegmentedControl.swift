//
//  GlassSegmentedControl.swift
//  NurseryConnect
//
//  Purpose: Reusable glass segmented control for diary/profile switching.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - DiaryTab

/// Tab selection used by the child diary screen.
enum DiaryTab: String, CaseIterable {
    case todaysDiary = "Today's Diary"
    case profile = "Profile"
}

// MARK: - GlassSegmentedControl

/// Capsule segmented control styled with clean neutral surfaces.
struct GlassSegmentedControl: View {
    /// External selection binding.
    @Binding var selection: DiaryTab

    /// Main control body.
    var body: some View {
        HStack(spacing: 4) {
            ForEach(DiaryTab.allCases, id: \.self) { tab in
                Button(action: { selection = tab }) {
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(selection == tab ? Color.white : Color.ncTextTertiary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(
                            selection == tab
                                ? LinearGradient(
                                    colors: [Color.ncPrimary, Color.ncPrimaryPressed],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(colors: [.clear, .clear], startPoint: .top, endPoint: .bottom),
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .frame(maxWidth: .infinity, minHeight: 46)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.85), lineWidth: 1)
        }
        .shadow(color: Color.ncPrimary.opacity(0.14), radius: 20, x: 0, y: 6)
        .animation(.spring(response: 0.3), value: selection)
    }
}
