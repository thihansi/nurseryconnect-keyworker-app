//
//  ChildTodayDiarySectionView.swift
//  NurseryConnect
//
//  Purpose: Displays the today's diary timeline and add-entry affordance.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - ChildTodayDiarySectionView

/// Timeline section for today’s diary entries.
struct ChildTodayDiarySectionView: View {
    let entries: [DiaryEntry]
    let onAddEntry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 12) {
                    SectionHeaderView(title: "Today’s diary", subtitle: "Chronological care log")
                        .layoutPriority(1)
                    TimestampComplianceInfoButton()
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)

                VStack(alignment: .leading, spacing: 16) {
                    SectionHeaderView(title: "Today’s diary", subtitle: "Chronological care log")
                    TimestampComplianceInfoButton()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
            }

            if entries.isEmpty {
                EmptyStateView(
                    icon: "calendar.badge.clock",
                    title: "No entries yet today",
                    message: "Capture meals, sleep, and learning moments as they happen."
                )
                .padding(.horizontal, LayoutConstants.horizontalPadding)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(entries, id: \.id) { entry in
                        DiaryEntryCard(entry: entry)
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
            }

            Button(action: onAddEntry) {
                Text("Add Entry")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.primaryTeal)
                    .foregroundStyle(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
            }
            .padding(.horizontal, LayoutConstants.horizontalPadding)
            .padding(.bottom, 24)
            .accessibilityIdentifier("DiaryAddEntryButton")
        }
    }
}

#Preview {
    ChildTodayDiarySectionView(entries: [], onAddEntry: {})
        .padding()
}

