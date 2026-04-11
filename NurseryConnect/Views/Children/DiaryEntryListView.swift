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
                    DiaryRichEntryCard(entry: entry)
                }
            }
        }
    }

    /// Descending sort for chronological display.
    private var sortedEntries: [DiaryEntry] {
        entries.sorted { $0.timestamp > $1.timestamp }
    }
}

// MARK: - DiaryRichEntryCard

/// Card-style row for one diary entry.
private struct DiaryRichEntryCard: View {
    let entry: DiaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            headerRow
            typeSpecificContent
        }
        .padding(14)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(typeStyle.borderColor)
                .frame(width: 3)
                .padding(.vertical, 2)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 0.5)
        }
    }

    private var headerRow: some View {
        HStack(alignment: .center, spacing: 8) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(typeStyle.iconBackground)
                .frame(width: 22, height: 22)
                .overlay {
                    Image(systemName: typeStyle.icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(typeStyle.iconTint)
                }
            Text(entryTitle)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.primary)
                .lineLimit(1)
            Spacer(minLength: 0)
            Text(entry.timestamp.ncFormattedShortTime())
                .font(.system(size: 12, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(Color.secondary)
        }
    }

    @ViewBuilder
    private var typeSpecificContent: some View {
        switch entry.entryType ?? .activity {
        case .sleep:
            sleepContent
        case .meal:
            mealContent
        case .wellbeing:
            wellbeingContent
        case .activity:
            activityContent
        case .milestone:
            milestoneContent
        case .nappy:
            nappyContent
        default:
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
                    .lineLimit(2)
            }
        }
    }

    private var sleepContent: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(sleepDurationText)
                .font(.system(size: 35, weight: .bold))
                .foregroundStyle(Color(hex: "#3F8F79"))
            if let start = entry.sleepStart, let end = entry.sleepEnd {
                Text("\(start.ncFormattedShortTime()) \u{2192} \(end.ncFormattedShortTime())")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.secondary)
            }
        }
    }

    private var mealContent: some View {
        VStack(alignment: .leading, spacing: 7) {
            if isDrinkOnlyMeal {
                HStack(spacing: 6) {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(Color(hex: "#4F7BAA"))
                    Text(drinkDetailsLine)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.primary)
                }
            } else if entry.mealFoodItems.isEmpty {
                Text("No foods recorded")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
            } else {
                FlowChipsView(labels: entry.mealFoodItems)
            }

            if !isDrinkOnlyMeal {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(hex: "#E8E8ED"))
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(hex: "#3F8F79"))
                            .frame(width: geo.size.width * mealConsumptionFraction, height: 4)
                    }
                }
                .frame(height: 4)
            }

            HStack {
                Text(mealConsumptionText)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color.secondary)
                Spacer(minLength: 0)
                Text(drinkDetailsLine)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color.secondary)
            }
        }
    }

    private var wellbeingContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            MoodPill(mood: entry.moodRating)
            if let social = socialNoteText {
                Text(social)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
                    .lineLimit(1)
            }
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
                    .lineLimit(2)
            }
        }
    }

    private var activityContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if let area = entry.eyfsArea {
                    EntryChip(text: area.displayTitle, background: Color(hex: "#E6F1FB"), foreground: Color(hex: "#4F7BAA"))
                }
                if let duration = entry.activityDurationMinutes {
                    EntryChip(text: "\(duration) min", background: Color(hex: "#F1F1F5"), foreground: Color(hex: "#6E6E73"))
                }
                if let setting = entry.activitySetting {
                    EntryChip(
                        text: setting.capitalized,
                        background: Color(hex: "#F1F1F5"),
                        foreground: Color(hex: "#6E6E73")
                    )
                }
            }
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
                    .lineLimit(2)
            }
        }
    }

    private var milestoneContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let area = entry.eyfsArea {
                EntryChip(text: area.displayTitle, background: Color(hex: "#EEEDFE"), foreground: Color(hex: "#534AB7"))
            }
            Text("\(entry.milestoneAgeBand ?? "Age band not set") \u{00B7} \(milestoneLevelTitle)")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.secondary)
            Text(entry.milestoneTitle ?? entry.details)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.primary)
                .lineLimit(2)
            HStack(spacing: 5) {
                Circle()
                    .fill(Color(hex: "#7F74E6"))
                    .frame(width: 6, height: 6)
                Text(milestoneLevelTitle)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color(hex: "#534AB7"))
            }
        }
    }

    private var nappyContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            EntryChip(
                text: entry.nappyType?.displayTitle ?? "Not specified",
                background: Color(hex: "#F1EFE8"),
                foreground: Color(hex: "#6E6E73")
            )
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
                    .lineLimit(2)
            }
        }
    }

    private var entryTitle: String {
        switch entry.entryType ?? .activity {
        case .sleep:
            if let start = entry.sleepStart {
                return Calendar.current.component(.hour, from: start) < 11 ? "Morning Nap" : "Afternoon Nap"
            }
            return "Sleep"
        case .meal:
            return entry.mealSlot?.displayTitle ?? "Meal"
        case .wellbeing:
            return "Wellbeing"
        case .activity:
            return entry.activityType ?? "Activity"
        case .milestone:
            return "Milestone"
        case .nappy:
            return "Nappy change"
        case .arrival:
            return "Arrival"
        case .departure:
            return "Departure"
        }
    }

    private var sleepDurationText: String {
        var draft = DiaryEntryDraft.empty(childId: entry.childId, entryType: .sleep)
        draft.details = entry.details
        draft.sleepStart = entry.sleepStart
        draft.sleepEnd = entry.sleepEnd
        guard let text = draft.ncSleepDurationText() else { return "0h 0m" }
        return text.replacingOccurrences(of: "Duration: ", with: "")
    }

    private var mealConsumptionFraction: CGFloat {
        switch entry.mealConsumption ?? .none {
        case .none, .refused: return 0
        case .little: return 0.25
        case .half: return 0.50
        case .most: return 0.75
        case .all: return 1.0
        }
    }

    private var mealConsumptionText: String {
        guard let consumption = entry.mealConsumption else { return "No consumption logged" }
        return "\(consumption.displayTitle) eaten"
    }

    private var drinkDetailsLine: String {
        let drink = entry.drinkType?.displayTitle ?? "Drink"
        let amount = entry.fluidIntakeMl.map { "\($0)ml" } ?? "\u{2014}"
        return "\(drink) \u{00B7} \(amount)"
    }

    private var isDrinkOnlyMeal: Bool {
        entry.mealFoodItems.isEmpty && entry.fluidIntakeMl != nil
    }

    private var socialNoteText: String? {
        let lines = entry.details.split(separator: "\n").map(String.init)
        return lines.first(where: { $0.localizedCaseInsensitiveContains("social") })
    }

    private var milestoneLevelTitle: String {
        switch (entry.milestoneLevel ?? "").lowercased() {
        case "emerging": return "Emerging"
        case "expected": return "Expected"
        case "exceeding": return "Exceeding"
        default: return "Expected"
        }
    }

    private var typeStyle: EntryTypeStyle {
        switch entry.entryType ?? .activity {
        case .sleep:
            return EntryTypeStyle(icon: "bed.double.fill", borderColor: Color(hex: "#9FE1CB"), iconBackground: Color(hex: "#E1F5EE"), iconTint: Color(hex: "#3F8F79"))
        case .meal:
            return EntryTypeStyle(icon: "fork.knife", borderColor: Color(hex: "#FAC775"), iconBackground: Color(hex: "#FAEEDA"), iconTint: Color(hex: "#B0802D"))
        case .wellbeing:
            return EntryTypeStyle(icon: "heart.fill", borderColor: Color(hex: "#F4C0D1"), iconBackground: Color(hex: "#FBEAF0"), iconTint: Color(hex: "#C15A82"))
        case .activity:
            return EntryTypeStyle(icon: "figure.play", borderColor: Color(hex: "#B5D4F4"), iconBackground: Color(hex: "#E6F1FB"), iconTint: Color(hex: "#4F7BAA"))
        case .milestone:
            return EntryTypeStyle(icon: "star.fill", borderColor: Color(hex: "#CECBF6"), iconBackground: Color(hex: "#EEEDFE"), iconTint: Color(hex: "#6A60CF"))
        case .nappy:
            return EntryTypeStyle(icon: "drop.fill", borderColor: Color(hex: "#D3D1C7"), iconBackground: Color(hex: "#F1EFE8"), iconTint: Color(hex: "#75736A"))
        case .arrival, .departure:
            return EntryTypeStyle(icon: "clock.fill", borderColor: Color(hex: "#D3D1C7"), iconBackground: Color(hex: "#F1EFE8"), iconTint: Color(hex: "#75736A"))
        }
    }
}

private struct EntryTypeStyle {
    let icon: String
    let borderColor: Color
    let iconBackground: Color
    let iconTint: Color
}

private struct EntryChip: View {
    let text: String
    let background: Color
    let foreground: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background, in: Capsule())
            .foregroundStyle(foreground)
    }
}

private struct MoodPill: View {
    let mood: MoodRating?

    var body: some View {
        let title = mood?.displayTitle ?? "Mood not logged"
        let colors = moodColors
        return Text("\(mood?.displayEmoji ?? "") \(title)".trimmingCharacters(in: .whitespaces))
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(colors.background, in: Capsule())
            .foregroundStyle(colors.foreground)
    }

    private var moodColors: (background: Color, foreground: Color) {
        switch mood {
        case .happy:
            return (Color(hex: "#EAF8EF"), Color(hex: "#1E7A4E"))
        case .settled:
            return (Color(hex: "#EEF7FB"), Color(hex: "#286C9E"))
        case .unsettled:
            return (Color(hex: "#FFF2E8"), Color(hex: "#9A5A1B"))
        case .upset:
            return (Color(hex: "#FDECEE"), Color(hex: "#A33A50"))
        case .unwell:
            return (Color(hex: "#F3EEF9"), Color(hex: "#694A9A"))
        case nil:
            return (Color(hex: "#F1F1F5"), Color(hex: "#6E6E73"))
        }
    }
}

private struct FlowChipsView: View {
    let labels: [String]

    var body: some View {
        HStack(spacing: 7) {
            ForEach(labels.prefix(4), id: \.self) { label in
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color(hex: "#F4F4F7"), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .foregroundStyle(Color(hex: "#3A3A3C"))
            }
            if labels.count > 4 {
                Text("+\(labels.count - 4)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color.secondary)
            }
        }
        .lineLimit(1)
    }
}
