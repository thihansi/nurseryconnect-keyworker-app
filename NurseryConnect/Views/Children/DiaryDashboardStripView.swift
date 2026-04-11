//
//  DiaryDashboardStripView.swift
//  NurseryConnect
//
//  Purpose: Dashboard summary cards for today's diary entries.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - DiaryDashboardStripView

/// Grid summary of today's diary metrics.
struct DiaryDashboardStripView: View {
    /// Source entries for metrics.
    let entries: [DiaryEntry]
    /// Child profile (reserved for future personalization).
    let child: Child

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            moodCard
            sleepCard
            lastMealCard
            activitiesCard
        }
        .padding(.horizontal, LayoutConstants.horizontalPadding)
    }

    private var columns: [GridItem] {
        [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
    }

    private var sortedEntries: [DiaryEntry] {
        entries.sorted { $0.timestamp > $1.timestamp }
    }

    private var moodCard: some View {
        let latestWellbeing = sortedEntries.first { $0.entryType == .wellbeing }
        let moodTitle = latestWellbeing?.moodRating?.displayTitle ?? "Not logged"
        let sublabel: String = {
            if let timestamp = latestWellbeing?.timestamp {
                return "Last check \u{00B7} \(timestamp.ncFormattedShortTime())"
            }
            return "No entries today"
        }()
        return DashboardSummaryCard(
            icon: "face.smiling",
            iconBackground: Color.ncMoodAccent,
            iconForeground: Color(hex: "#E6B000"),
            label: "MOOD",
            value: moodTitle,
            sublabel: sublabel
        )
    }

    private var sleepCard: some View {
        let sleepEntries = sortedEntries.filter { $0.entryType == .sleep }
        let totalMinutes = sleepEntries.reduce(0) { partial, entry in
            guard let start = entry.sleepStart, let end = entry.sleepEnd, end > start else {
                return partial
            }
            return partial + Int(end.timeIntervalSince(start) / 60)
        }
        let value = totalMinutes > 0 ? "\(totalMinutes / 60)h \(totalMinutes % 60)m" : "\u{2014}"
        let naps = sleepEntries.count
        let sublabel = naps > 0 ? "\(naps) nap\(naps == 1 ? "" : "s") logged" : "No naps today"
        return DashboardSummaryCard(
            icon: "moon.zzz",
            iconBackground: Color.ncSleepAccent,
            iconForeground: Color(hex: "#3DBFFF"),
            label: "SLEEP TODAY",
            value: value,
            sublabel: sublabel
        )
    }

    private var lastMealCard: some View {
        let mealEntry = sortedEntries.first { $0.entryType == .meal }
        let value = mealEntry?.mealSlot?.displayTitle ?? "Not logged"
        let sublabel: String = {
            guard let mealEntry else { return "No meals today" }
            let drinkText = mealEntry.drinkType?.displayTitle ?? "Drink"
            let fluidText = mealEntry.fluidIntakeMl.map { "\($0)ml" } ?? "\u{2014}"
            if let consumption = mealEntry.mealConsumption {
                return "\(consumption.displayTitle) eaten \u{00B7} \(drinkText) \u{00B7} \(fluidText)"
            }
            return "\(drinkText) \u{00B7} \(fluidText)"
        }()
        return DashboardSummaryCard(
            icon: "fork.knife",
            iconBackground: Color.ncMealsAccent,
            iconForeground: Color(hex: "#FF7A3D"),
            label: "LAST MEAL",
            value: value,
            sublabel: sublabel
        )
    }

    private var activitiesCard: some View {
        let activityEntries = sortedEntries.filter { $0.entryType == .activity }
        let count = activityEntries.count
        let value = count > 0 ? "\(count) logged" : "None today"
        let sublabel = activityEntries.first?.eyfsArea?.displayTitle ?? "No activities today"
        return DashboardSummaryCard(
            icon: "figure.play",
            iconBackground: Color.ncActivitiesAccent,
            iconForeground: Color(hex: "#00AA7A"),
            label: "ACTIVITIES",
            value: value,
            sublabel: sublabel
        )
    }
}

private struct DashboardSummaryCard: View {
    let icon: String
    let iconBackground: Color
    let iconForeground: Color
    let label: String
    let value: String
    let sublabel: String

    var body: some View {
        HStack(spacing: 9) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(iconBackground.opacity(0.15))
                .frame(width: 36, height: 36)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(iconForeground)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(Color.ncTextTertiary)
                    .textCase(.uppercase)
                Text(value)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.ncTextPrimary)
                    .lineLimit(1)
                Text(sublabel)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(Color.ncTextTertiary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.horizontal, 11)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.85), lineWidth: 1)
        }
        .shadow(color: Color.ncPrimary.opacity(0.14), radius: 20, x: 0, y: 6)
    }
}
