//
//  SmartTimetableView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

struct SmartTimetableView: View {
    let child: Child
    let entries: [DiaryEntry]
    let onLogNow: (DiaryEntryType, MealSlot?) -> Void

    @State private var acknowledgedMealSlots: Set<String> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !overdueMealTitles.isEmpty {
                Text("⚠️ Overdue logs: \(overdueMealTitles.joined(separator: ", ")). Please log these as soon as possible.")
                    .font(.ncCaption.weight(.semibold))
                    .foregroundStyle(Color.ncAlert)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.alertRed.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            }
            ForEach(slots) { slot in
                slotCard(slot)
            }
        }
    }

    private var overdueMealTitles: [String] {
        slots.filter { $0.entryType == .meal && $0.state == .overdue }.map(\.title)
    }

    private func slotCard(_ slot: TimetableSlotViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(slot.timeRange).font(.caption).foregroundStyle(Color.textSecondary)
                    Text(slot.title).font(.ncHeadline)
                }
                Spacer()
                Label(slot.state.label, systemImage: slot.state.icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(slot.state.tint)
            }
            if !slot.loggedSummary.isEmpty {
                Text(slot.loggedSummary).font(.ncCaption).foregroundStyle(Color.ncTextSecondary)
            }
            if slot.entryType == .meal && !child.allergies.isEmpty {
                Toggle("Check allergens", isOn: Binding(
                    get: { acknowledgedMealSlots.contains(slot.id.uuidString) },
                    set: { newValue in
                        if newValue {
                            acknowledgedMealSlots.insert(slot.id.uuidString)
                        } else {
                            acknowledgedMealSlots.remove(slot.id.uuidString)
                        }
                    }
                ))
                .font(.caption)
                Text("Allergies: \(child.allergies.joined(separator: ", "))")
                    .font(.caption2)
                    .foregroundStyle(Color.ncWarning)
            }
            if slot.state != .logged {
                Button("Log Now") {
                    onLogNow(slot.entryType, slot.mealSlot)
                }
                .buttonStyle(NCPrimaryButtonStyle())
                .disabled(slot.entryType == .meal && !child.allergies.isEmpty && !acknowledgedMealSlots.contains(slot.id.uuidString))
            }
        }
        .padding(12)
        .ncCardStyle()
    }

    private var slots: [TimetableSlotViewModel] {
        TimetableSlotViewModel.makeAll(entries: entries, now: Date())
    }
}

struct TimetableSlotViewModel: Identifiable {
    enum SlotState {
        case logged
        case current
        case upcoming
        case overdue

        var label: String {
            switch self {
            case .logged: return "Logged"
            case .current: return "Current"
            case .upcoming: return "Upcoming"
            case .overdue: return "Overdue"
            }
        }

        var icon: String {
            switch self {
            case .logged: return "checkmark.circle.fill"
            case .current: return "dot.radiowaves.left.and.right"
            case .upcoming: return "clock"
            case .overdue: return "exclamationmark.circle.fill"
            }
        }

        var tint: Color {
            switch self {
            case .logged: return .successGreen
            case .current: return .ncPrimary
            case .upcoming: return .ncTextSecondary
            case .overdue: return .ncAlert
            }
        }
    }

    let id = UUID()
    let title: String
    let timeRange: String
    let startHour: Int
    let startMinute: Int
    let endHour: Int
    let endMinute: Int
    let entryType: DiaryEntryType
    let mealSlot: MealSlot?
    let state: SlotState
    let loggedSummary: String

    static func makeAll(entries: [DiaryEntry], now: Date) -> [TimetableSlotViewModel] {
        let definitions: [(String, String, Int, Int, Int, Int, DiaryEntryType, MealSlot?)] = [
            ("Arrival & Morning Mood", "07:30 – 08:30", 7, 30, 8, 30, .wellbeing, nil),
            ("Breakfast", "08:30 – 09:00", 8, 30, 9, 0, .meal, .breakfast),
            ("Morning Activity", "09:00 – 11:00", 9, 0, 11, 0, .activity, nil),
            ("Morning Snack", "10:30 – 11:00", 10, 30, 11, 0, .meal, .morningSnack),
            ("Nappy / Toilet Check", "11:00 – 11:30", 11, 0, 11, 30, .nappy, nil),
            ("Lunch", "11:30 – 12:30", 11, 30, 12, 30, .meal, .lunch),
            ("Nap / Rest Time", "12:30 – 14:30", 12, 30, 14, 30, .sleep, nil),
            ("Afternoon Snack", "14:30 – 15:00", 14, 30, 15, 0, .meal, .afternoonSnack),
            ("Afternoon Activity", "15:00 – 16:30", 15, 0, 16, 30, .activity, nil),
            ("Nappy / Toilet Check", "16:00 – 16:30", 16, 0, 16, 30, .nappy, nil),
            ("End of Day Wellbeing", "16:30 – 17:00", 16, 30, 17, 0, .wellbeing, nil)
        ]
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: now)

        return definitions.map { definition in
            let entry = entries.first { entry in
                guard entry.entryType == definition.6 else { return false }
                if definition.6 == .meal {
                    return entry.mealSlot == definition.7
                }
                return true
            }
            let start = calendar.date(bySettingHour: definition.2, minute: definition.3, second: 0, of: day) ?? now
            let end = calendar.date(bySettingHour: definition.4, minute: definition.5, second: 0, of: day) ?? now
            let state: SlotState
            if entry != nil {
                state = .logged
            } else if now > end {
                state = .overdue
            } else if now >= start && now <= end {
                state = .current
            } else {
                state = .upcoming
            }
            return TimetableSlotViewModel(
                title: definition.0,
                timeRange: definition.1,
                startHour: definition.2,
                startMinute: definition.3,
                endHour: definition.4,
                endMinute: definition.5,
                entryType: definition.6,
                mealSlot: definition.7,
                state: state,
                loggedSummary: entry?.details ?? ""
            )
        }
    }
}
