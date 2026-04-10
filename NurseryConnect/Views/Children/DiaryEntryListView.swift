//
//  DiaryEntryListView.swift
//  NurseryConnect
//
//  Purpose: Custom stacked diary entry list with compliance affordances.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - DiaryEntryListView

/// Custom list view for diary entries.
struct DiaryEntryListView: View {
    /// Source entries shown newest first.
    let entries: [DiaryEntry]

    /// Main list body.
    var body: some View {
        VStack(spacing: 12) {
            if sortedEntries.isEmpty {
                EmptyStateView(icon: "calendar.badge.clock", title: "No entries yet today", message: "Capture meals, sleep, and learning moments as they happen.")
            } else {
                ForEach(sortedEntries, id: \.id) { entry in
                    DiaryTimelineEntryCard(entry: entry)
                }
            }
        }
    }

    /// Descending sort for chronological display.
    private var sortedEntries: [DiaryEntry] {
        entries.sorted { $0.timestamp > $1.timestamp }
    }
}

// MARK: - DiaryTimelineEntryCard

/// Glass card representing one diary row.
private struct DiaryTimelineEntryCard: View {
    /// Entry displayed by the card.
    let entry: DiaryEntry
    /// Alert toggle for timestamp compliance explanation.
    @State private var showTimestampInfo = false

    /// Main card body.
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            headerRow
            Text(entry.details)
                .font(.subheadline)
                .lineLimit(2)
                .foregroundStyle(Color.textPrimary)
            badgesRow
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(alignment: .leading) { Rectangle().fill((entry.entryType ?? .activity).accentColor).frame(width: 4) }
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1) }
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        .alert("Timestamp Locked", isPresented: $showTimestampInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Timestamps are automatically recorded and cannot be modified to comply with EYFS statutory requirements")
        }
    }

    /// Top metadata row.
    private var headerRow: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: (entry.entryType ?? .activity).icon)
                Text((entry.entryType ?? .activity).label)
                    .font(.headline.weight(.semibold))
            }
            Spacer(minLength: 0)
            Text(entry.timestamp.formatted(date: .omitted, time: .shortened))
                .font(.caption)
                .monospacedDigit()
            Image(systemName: "lock.fill")
                .foregroundStyle(.secondary)
                .accessibilityLabel("Timestamp locked — EYFS compliance")
                .onTapGesture { showTimestampInfo = true }
        }
    }

    /// Entry badges based on the type.
    @ViewBuilder
    private var badgesRow: some View {
        if let type = entry.entryType {
            HStack(spacing: 6) {
                switch type {
                case .activity:
                    if let area = entry.eyfsArea { Chip(text: area.displayTitle, tint: .blue) }
                case .meal:
                    if let meal = entry.mealConsumption { Chip(text: meal.displayTitle, tint: .orange) }
                    if let fluid = entry.fluidIntakeMl { Chip(text: "\(fluid)ml", tint: .cyan) }
                case .wellbeing:
                    if let mood = entry.moodRating {
                        Chip(symbolName: mood.sfSymbolName, text: mood.displayTitle, tint: .pink)
                    }
                case .milestone:
                    if let area = entry.eyfsArea { Chip(text: area.displayTitle, tint: .purple) }
                    Chip(text: "⭐ Milestone", tint: .yellow)
                default:
                    EmptyView()
                }
            }
        }
    }
}

// MARK: - Chip

/// Simple capsule badge used in card footer rows.
private struct Chip: View {
    /// Optional SF Symbol rendered before text.
    var symbolName: String?
    /// Chip label.
    let text: String
    /// Chip tint color.
    let tint: Color

    /// Body content.
    var body: some View {
        HStack(spacing: 4) {
            if let symbolName {
                Image(systemName: symbolName)
                    .font(.caption2.weight(.semibold))
            }
            Text(text)
                .font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(tint.opacity(0.15), in: Capsule())
        .foregroundStyle(tint)
    }
}
