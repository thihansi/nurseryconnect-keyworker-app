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
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selection == tab ? Color.white : Color.secondary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(selection == tab ? Color(hex: "#534AB7") : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(Color.white, in: Capsule())
        .overlay {
            Capsule()
                .stroke(Color.black.opacity(0.06), lineWidth: 0.5)
        }
        .animation(.spring(response: 0.3), value: selection)
    }
}
