//
//  DailyScheduleService.swift
//  NurseryConnect
//
//  Purpose: Seeds a child/day timetable so keyworkers start from planned tasks.
//

import Foundation
import SwiftData

// MARK: - ScheduledTaskTemplate

struct ScheduledTaskTemplate: Sendable {
    let type: DiaryEntryType
    let title: String
    let scheduledHour: Int
    let scheduledMinute: Int
    let notes: String
}

// MARK: - DailyScheduleService

enum DailyScheduleService {
    static let defaultDailySchedule: [ScheduledTaskTemplate] = [
        ScheduledTaskTemplate(type: .arrival, title: "Arrival Check-in", scheduledHour: 8, scheduledMinute: 30, notes: "Record arrival mood and who dropped off."),
        ScheduledTaskTemplate(type: .moodCheckIn, title: "Arrival Mood Check-in", scheduledHour: 8, scheduledMinute: 45, notes: "How is the child feeling this morning?"),
        ScheduledTaskTemplate(type: .meal, title: "Breakfast", scheduledHour: 9, scheduledMinute: 0, notes: "Log what was eaten and fluid intake."),
        ScheduledTaskTemplate(type: .nappyChange, title: "Morning Nappy Check", scheduledHour: 10, scheduledMinute: 0, notes: "Check and change if needed."),
        ScheduledTaskTemplate(type: .activity, title: "Morning Activity", scheduledHour: 10, scheduledMinute: 30, notes: "Log EYFS activity — outdoor or indoor play."),
        ScheduledTaskTemplate(type: .meal, title: "Lunch", scheduledHour: 12, scheduledMinute: 0, notes: "Log meal, portion size, and fluid intake."),
        ScheduledTaskTemplate(type: .moodCheckIn, title: "Midday Mood Check-in", scheduledHour: 12, scheduledMinute: 30, notes: "Log child's emotional state at midday."),
        ScheduledTaskTemplate(type: .nappyChange, title: "Post-Lunch Nappy Check", scheduledHour: 12, scheduledMinute: 45, notes: "Check and change after lunch."),
        ScheduledTaskTemplate(type: .sleep, title: "Afternoon Nap", scheduledHour: 13, scheduledMinute: 0, notes: "Record sleep start, end, and position."),
        ScheduledTaskTemplate(type: .meal, title: "Afternoon Snack", scheduledHour: 15, scheduledMinute: 0, notes: "Log snack and fluid intake."),
        ScheduledTaskTemplate(type: .activity, title: "Afternoon Activity", scheduledHour: 15, scheduledMinute: 30, notes: "Log EYFS activity — creative or educational."),
        ScheduledTaskTemplate(type: .nappyChange, title: "Afternoon Nappy Check", scheduledHour: 16, scheduledMinute: 0, notes: "Check and change before home time."),
        ScheduledTaskTemplate(type: .moodCheckIn, title: "Departure Mood Check-in", scheduledHour: 16, scheduledMinute: 30, notes: "Log child's emotional state at departure."),
        ScheduledTaskTemplate(type: .departure, title: "Departure Check-out", scheduledHour: 17, scheduledMinute: 0, notes: "Record departure time and authorised collector.")
    ]

    @MainActor
    static func seedDailyScheduleIfNeeded(for childId: UUID, on day: Date, context: ModelContext) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: day)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }

        let childUUID = childId
        let predicate = #Predicate<DiaryEntry> { entry in
            entry.childId == childUUID && entry.timestamp >= startOfDay && entry.timestamp < endOfDay
        }
        let descriptor = FetchDescriptor<DiaryEntry>(predicate: predicate)
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        for template in defaultDailySchedule {
            var components = calendar.dateComponents([.year, .month, .day], from: startOfDay)
            components.hour = template.scheduledHour
            components.minute = template.scheduledMinute
            components.second = 0
            guard let scheduledDate = calendar.date(from: components) else { continue }
            let entry = DiaryEntry(
                id: UUID(),
                childId: childId,
                timestamp: scheduledDate,
                entryTypeRaw: template.type.rawValue,
                details: template.notes,
                title: template.title,
                notes: template.notes,
                isCompleted: false,
                completedAt: nil
            )
            context.insert(entry)
        }

        try? context.save()
    }
}

