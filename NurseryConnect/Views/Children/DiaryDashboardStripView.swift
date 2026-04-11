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
            iconBackground: Color(hex: "#F8EDF8"),
            iconForeground: Color(hex: "#A355BF"),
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
            iconBackground: Color(hex: "#E8F8F4"),
            iconForeground: Color(hex: "#2B9B86"),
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
            iconBackground: Color(hex: "#FFF2DD"),
            iconForeground: Color(hex: "#B57A22"),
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
            iconBackground: Color(hex: "#EAF0FF"),
            iconForeground: Color(hex: "#4D63C8"),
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
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(iconBackground)
                .frame(width: 28, height: 28)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(iconForeground)
                }
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.0)
                .foregroundStyle(Color.secondary)
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.primary)
                .lineLimit(1)
            Text(sublabel)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(hex: "#FCFBFF"), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color(hex: "#DDD9FA"), lineWidth: 0.7)
        }
    }
}
