//
//  DiaryEntryCard.swift
//  NurseryConnect
//
//  Purpose: Timeline row styling for a single diary entry.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-22
//

import SwiftUI

// MARK: - DiaryEntryCard

/// Card used in the chronological diary list.
struct DiaryEntryCard: View {
    /// Persisted diary row.
    let entry: DiaryEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let type = entry.entryType {
                DiaryEntryTypeIcon(type: type)
            } else {
                Image(systemName: "questionmark.circle")
                    .font(.headline)
                    .padding(10)
                    .background(Color.primaryTeal.opacity(0.12))
                    .clipShape(Circle())
            }
            VStack(alignment: .leading, spacing: 8) {
                metaHeaderRow
                Text(entry.details)
                    .font(.subheadline)
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(LayoutConstants.horizontalPadding)
        .ncCardStyle()
    }

    @ViewBuilder
    private var metaHeaderRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(entry.timestamp.ncFormattedShortTime())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                    .monospacedDigit()
                if let type = entry.entryType {
                    Text(type.displayTitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.textPrimary)
                        .layoutPriority(1)
                }
                Spacer(minLength: 8)
                TimestampComplianceInfoButton()
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(entry.timestamp.ncFormattedShortTime())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.textSecondary)
                        .monospacedDigit()
                    if let type = entry.entryType {
                        Text(type.displayTitle)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
                    }
                }
                HStack {
                    Spacer(minLength: 0)
                    TimestampComplianceInfoButton()
                }
            }
        }
    }
}

#Preview {
    DiaryEntryCard(
        entry: DiaryEntry(
            id: UUID(),
            childId: UUID(),
            timestamp: Date(),
            entryTypeRaw: DiaryEntryType.meal.rawValue,
            details: "Lunch eaten well with water."
        )
    )
    .padding()
    .background(Color.softBackground)
}
