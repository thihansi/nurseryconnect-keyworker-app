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
        HStack(spacing: 0) {
            UnevenRoundedRectangle(
                topLeadingRadius: 18,
                bottomLeadingRadius: 18,
                bottomTrailingRadius: 0,
                topTrailingRadius: 0
            )
                .fill(typeStyle.borderColor)
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 10) {
                headerRow
                typeSpecificContent
            }
            .padding(14)
        }
        .background(Color.ncSurfacePrimary.opacity(0.9), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.ncBorderSubtle, lineWidth: 1)
        }
        .ncCardShadow()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var headerRow: some View {
        HStack(alignment: .center, spacing: 8) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(typeStyle.iconBackground)
                .frame(width: 22, height: 22)
                .overlay {
                    Image(systemName: typeStyle.icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(typeStyle.iconTint)
                }
            Text(entryTitle)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.ncTextPrimary)
                .lineLimit(1)
            Spacer(minLength: 0)
            Text(entry.timestamp.ncFormattedShortTime())
                .font(.system(size: 11, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(Color.ncTextTertiary)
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
                .font(.system(size: 22, weight: .heavy))
                .foregroundStyle(Color.ncSleepTint)
            if let start = entry.sleepStart, let end = entry.sleepEnd {
                Text("\(start.ncFormattedShortTime()) \u{2192} \(end.ncFormattedShortTime())")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.ncTextSecondary)
            }
        }
    }

    private var mealContent: some View {
        VStack(alignment: .leading, spacing: 7) {
            if isDrinkOnlyMeal {
                HStack(spacing: 6) {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(Color.ncSleepTint)
                    Text(drinkDetailsLine)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color.ncTextPrimary)
                }
            } else if entry.mealFoodItems.isEmpty {
                Text("No foods recorded")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.ncTextSecondary)
            } else {
                Text(entry.mealFoodItems.prefix(2).joined(separator: ", "))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.ncMealsTint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                FlowChipsView(labels: entry.mealFoodItems)
            }

            if !isDrinkOnlyMeal {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color.ncPrimary.opacity(0.12))
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.ncPrimary, Color.ncSleepAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * mealConsumptionFraction, height: 4)
                    }
                }
                .frame(height: 4)
            }

            HStack {
                Text(mealConsumptionText)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color.ncTextSecondary)
                Spacer(minLength: 0)
                if !isDrinkOnlyMeal {
                    Text(drinkDetailsLine)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Color.ncTextSecondary)
                }
            }
        }
    }

    private var wellbeingContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            MoodPill(mood: entry.moodRating)
            Text(entry.moodRating?.displayTitle ?? "Mood not logged")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.ncMoodTint)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            if let social = socialNoteText {
                Text(social)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.ncTextSecondary)
                    .lineLimit(1)
            }
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.ncTextSecondary)
                    .lineLimit(2)
            }
        }
    }

    private var activityContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let area = entry.eyfsArea {
                Text(area.displayTitle)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.ncActivitiesTint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            } else if let activityType = entry.activityType, !activityType.isEmpty {
                Text(activityType)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.ncActivitiesTint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            HStack(spacing: 6) {
                if let area = entry.eyfsArea {
                    EntryChip(
                        text: area.displayTitle,
                        background: Color.ncSleepAccent.opacity(0.18),
                        foreground: Color.ncSleepTint,
                        border: Color.ncSleepAccent.opacity(0.4)
                    )
                }
                if let duration = entry.activityDurationMinutes {
                    EntryChip(
                        text: "\(duration) min",
                        background: Color.ncSurfaceSecondary,
                        foreground: Color.ncTextSecondary,
                        border: Color.ncBorderSubtle
                    )
                }
                if let setting = entry.activitySetting {
                    EntryChip(
                        text: setting.capitalized,
                        background: Color.ncSurfaceSecondary,
                        foreground: Color.ncTextSecondary,
                        border: Color.ncBorderSubtle
                    )
                }
            }
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.ncTextSecondary)
                    .lineLimit(2)
            }
        }
    }

    private var milestoneContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.milestoneTitle ?? "Milestone recorded")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ncPrimaryPressed)
                .lineLimit(2)
            if let area = entry.eyfsArea {
                EntryChip(
                    text: area.displayTitle,
                    background: Color.ncSleepAccent.opacity(0.18),
                    foreground: Color.ncSleepTint,
                    border: Color.ncSleepAccent.opacity(0.4)
                )
            }
            Text("\(entry.milestoneAgeBand ?? "Age band not set") \u{00B7} \(milestoneLevelTitle)")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.ncTextSecondary)
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.ncTextPrimary)
                    .lineLimit(2)
            }
            HStack(spacing: 5) {
                Circle()
                    .fill(Color.ncPrimaryPressed)
                    .frame(width: 6, height: 6)
                Text(milestoneLevelTitle)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.ncPrimaryPressed)
            }
        }
    }

    private var nappyContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.nappyType?.displayTitle ?? "Not specified")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.ncPrimaryPressed)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            EntryChip(
                text: entry.nappyType?.displayTitle ?? "Not specified",
                background: Color.ncDiaryAccent.opacity(0.22),
                foreground: Color.ncPrimaryPressed,
                border: Color.ncDiaryAccent.opacity(0.45)
            )
            if !entry.details.isEmpty {
                Text(entry.details)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.ncTextSecondary)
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
            return EntryTypeStyle(icon: "bed.double.fill", borderColor: Color.ncSleepAccent, iconBackground: Color.ncSleepAccent.opacity(0.18), iconTint: Color.ncSleepTint)
        case .meal:
            return EntryTypeStyle(icon: "fork.knife", borderColor: Color.ncMealsAccent, iconBackground: Color.ncMealsAccent.opacity(0.18), iconTint: Color.ncMealsTint)
        case .wellbeing:
            return EntryTypeStyle(icon: "heart.fill", borderColor: Color.ncMoodAccent, iconBackground: Color.ncMoodAccent.opacity(0.18), iconTint: Color.ncMoodTint)
        case .activity:
            return EntryTypeStyle(icon: "figure.play", borderColor: Color.ncActivitiesAccent, iconBackground: Color.ncActivitiesAccent.opacity(0.18), iconTint: Color.ncActivitiesTint)
        case .milestone:
            return EntryTypeStyle(icon: "star.fill", borderColor: Color.ncPrimary, iconBackground: Color.ncPrimary.opacity(0.18), iconTint: Color.ncPrimaryPressed)
        case .nappy:
            return EntryTypeStyle(icon: "drop.fill", borderColor: Color.ncDiaryAccent, iconBackground: Color.ncDiaryAccent.opacity(0.22), iconTint: Color.ncPrimaryPressed)
        case .arrival, .departure:
            return EntryTypeStyle(icon: "clock.fill", borderColor: Color.ncDiaryAccent, iconBackground: Color.ncDiaryAccent.opacity(0.22), iconTint: Color.ncPrimaryPressed)
        }
    }

    private var accessibilitySummary: String {
        let timestamp = entry.timestamp.ncFormattedShortTime()
        switch entry.entryType ?? .activity {
        case .sleep:
            return "\(entryTitle) at \(timestamp), duration \(sleepDurationText)"
        case .meal:
            return "\(entryTitle) at \(timestamp), \(mealConsumptionText), \(drinkDetailsLine)"
        case .wellbeing:
            return "\(entryTitle) at \(timestamp), \(entry.moodRating?.displayTitle ?? "mood not logged")"
        case .activity:
            return "\(entryTitle) at \(timestamp), \(entry.details.isEmpty ? "details not added" : entry.details)"
        case .milestone:
            return "\(entryTitle) at \(timestamp), \(entry.milestoneTitle ?? "milestone recorded")"
        case .nappy:
            return "\(entryTitle) at \(timestamp), \(entry.nappyType?.displayTitle ?? "type not specified")"
        case .arrival, .departure:
            return "\(entryTitle) at \(timestamp)"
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
    let border: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background, in: Capsule())
            .foregroundStyle(foreground)
            .overlay {
                Capsule().stroke(border, lineWidth: 1)
            }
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
            .overlay {
                Capsule().stroke(colors.foreground.opacity(0.35), lineWidth: 1)
            }
    }

    private var moodColors: (background: Color, foreground: Color) {
        switch mood {
        case .happy:
            return (Color.ncMoodAccent.opacity(0.28), Color.ncMoodTint)
        case .settled:
            return (Color.ncStatusSuccessBackground, Color.ncStatusSuccess)
        case .unsettled:
            return (Color.ncStatusWarningBackground, Color.ncStatusWarning)
        case .upset:
            return (Color.ncStatusErrorBackground, Color.ncStatusError)
        case .unwell:
            return (Color.ncStatusErrorBackground, Color.ncStatusError)
        case nil:
            return (Color.ncSurfaceSecondary, Color.ncTextSecondary)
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
                    .background(Color.ncMealsAccent.opacity(0.18), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .foregroundStyle(Color.ncMealsTint)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.ncMealsAccent.opacity(0.4), lineWidth: 1)
                    }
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
