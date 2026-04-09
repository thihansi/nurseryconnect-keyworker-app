//
//  TaskEntrySheet.swift
//  NurseryConnect
//
//  Purpose: Task-specific diary data capture sheet for scheduled items.
//

import SwiftData
import SwiftUI

// MARK: - TaskEntrySheet

@MainActor
struct TaskEntrySheet: View {
    @Bindable var entry: DiaryEntry
    let onSaveAndComplete: () -> Void
    let onSaveOnly: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var concernEnabled = false
    @State private var concernText = ""
    @State private var sleepPosition = "Back"
    @State private var relationship = ""
    @State private var idVerified = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    typeSpecificFields
                    notesSection
                    saveAndCompleteButton
                    Button("Save note without completing") {
                        applySupplementaryNotes()
                        onSaveOnly()
                        dismiss()
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .navigationTitle(entry.scheduleTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .background(Color.softBackground)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Sections

    @ViewBuilder
    private var typeSpecificFields: some View {
        switch entry.entryType ?? .activity {
        case .meal:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Meal Details")
                Picker("Meal Slot", selection: mealSlotBinding) {
                    ForEach(MealSlot.allCases, id: \.self) { slot in
                        Text(slot.displayTitle).tag(slot.rawValue)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Portion", selection: mealConsumptionBinding) {
                    ForEach(MealConsumption.allCases, id: \.self) { portion in
                        Text(portion.displayTitle).tag(portion.rawValue)
                    }
                }

                Stepper(value: fluidBinding, in: 0...400, step: 50) {
                    Text("Fluid Intake: \(entry.fluidIntakeMl ?? 0)ml")
                }

                Picker("Drink Type", selection: drinkTypeBinding) {
                    ForEach(DrinkType.allCases.filter { $0 != .other }, id: \.self) { drink in
                        Text(drink.displayTitle).tag(drink.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }

        case .nappyChange, .nappy:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Nappy Details")
                HStack(spacing: 8) {
                    nappyPill("💧 Wet", value: NappyChangeType.wet.rawValue)
                    nappyPill("💩 Dirty", value: NappyChangeType.dirty.rawValue)
                }
                HStack(spacing: 8) {
                    nappyPill("💧💩 Both", value: NappyChangeType.both.rawValue)
                    nappyPill("✨ Clean", value: NappyChangeType.none.rawValue)
                }
                Toggle("Any observations of concern?", isOn: $concernEnabled)
                if concernEnabled {
                    TextField("Concern notes", text: $concernText, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)
                }
            }

        case .sleep:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Sleep Details")
                DatePicker("Sleep Start", selection: sleepStartBinding, displayedComponents: .hourAndMinute)
                DatePicker("Sleep End", selection: sleepEndBinding, displayedComponents: .hourAndMinute)
                Text("Duration: \(sleepDurationText)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                HStack(spacing: 8) {
                    sleepPositionPill("Back")
                    sleepPositionPill("Side")
                    sleepPositionPill("Supported")
                }
            }

        case .activity:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Activity Details")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(EYFSArea.allCases, id: \.self) { area in
                            let isSelected = entry.eyfsAreaRaw == area.rawValue
                            Button(area.displayTitle) {
                                entry.eyfsAreaRaw = area.rawValue
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(isSelected ? .white : Color.textPrimary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(isSelected ? Color.primaryTeal : Color.white, in: Capsule())
                        }
                    }
                }
                TextField("Activity description", text: $entry.details, axis: .vertical)
                    .lineLimit(3...6)
                    .textFieldStyle(.roundedBorder)
            }

        case .moodCheckIn:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("How is the child feeling?")
                Text("\(moodSlotLabel) CHECK-IN")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.textSecondary)
                HStack(spacing: 10) {
                    moodButton("😊", title: "Happy", rating: .happy)
                    moodButton("🙂", title: "Settled", rating: .settled)
                    moodButton("😕", title: "Unsettled", rating: .unsettled)
                    moodButton("😢", title: "Upset", rating: .upset)
                    moodButton("🤒", title: "Unwell", rating: .unwell)
                }
            }

        case .arrival, .departure:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Check-in Details")
                TextField("Who dropped off / collected the child?", text: $entry.notes)
                    .textFieldStyle(.roundedBorder)
                TextField("Relationship (e.g. Mother, Childminder)", text: $relationship)
                    .textFieldStyle(.roundedBorder)
                Toggle("ID verified", isOn: $idVerified)
            }

        case .incident, .milestone, .wellbeing:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Details")
                TextField("What happened?", text: $entry.details, axis: .vertical)
                    .lineLimit(4...8)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader("Notes")
            TextField("Additional notes", text: $entry.notes, axis: .vertical)
                .lineLimit(3...8)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var saveAndCompleteButton: some View {
        Button {
            applySupplementaryNotes()
            onSaveAndComplete()
            dismiss()
        } label: {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("Save & Mark Complete")
            }
            .font(.headline.weight(.bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Color.primaryTeal, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Bindings

    private var mealSlotBinding: Binding<String> {
        Binding(
            get: { entry.mealSlotRaw ?? MealSlot.breakfast.rawValue },
            set: { entry.mealSlotRaw = $0 }
        )
    }

    private var mealConsumptionBinding: Binding<String> {
        Binding(
            get: { entry.mealConsumptionRaw ?? MealConsumption.most.rawValue },
            set: { entry.mealConsumptionRaw = $0 }
        )
    }

    private var drinkTypeBinding: Binding<String> {
        Binding(
            get: { entry.drinkTypeRaw ?? DrinkType.water.rawValue },
            set: { entry.drinkTypeRaw = $0 }
        )
    }

    private var fluidBinding: Binding<Int> {
        Binding(
            get: { entry.fluidIntakeMl ?? 0 },
            set: { entry.fluidIntakeMl = $0 }
        )
    }

    private var sleepStartBinding: Binding<Date> {
        Binding(
            get: { entry.sleepStart ?? entry.timestamp },
            set: { entry.sleepStart = $0 }
        )
    }

    private var sleepEndBinding: Binding<Date> {
        Binding(
            get: { entry.sleepEnd ?? entry.timestamp },
            set: { entry.sleepEnd = $0 }
        )
    }

    // MARK: - UI helpers

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.bold))
            .foregroundStyle(Color.textSecondary)
            .textCase(.uppercase)
            .padding(.bottom, 8)
    }

    private func nappyPill(_ title: String, value: String) -> some View {
        let isSelected = entry.nappyTypeRaw == value
        return Button(title) {
            entry.nappyTypeRaw = value
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(isSelected ? .white : Color.textPrimary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.primaryTeal : Color.white, in: Capsule())
        .buttonStyle(.plain)
    }

    private func sleepPositionPill(_ value: String) -> some View {
        let isSelected = sleepPosition == value
        return Button(value) {
            sleepPosition = value
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(isSelected ? .white : Color.textPrimary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.primaryTeal : Color.white, in: Capsule())
        .buttonStyle(.plain)
    }

    private func moodButton(_ emoji: String, title: String, rating: MoodRating) -> some View {
        let isSelected = entry.moodRatingRaw == rating.rawValue
        return Button {
            entry.moodRatingRaw = rating.rawValue
            entry.notes = "slot=\(moodSlotLabel.lowercased());emoji=\(emoji)"
        } label: {
            VStack(spacing: 4) {
                Text(emoji)
                    .font(.system(size: 30))
                    .frame(width: 64, height: 64)
                    .background(isSelected ? Color.primaryTeal.opacity(0.18) : Color.gray.opacity(0.1), in: Circle())
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .buttonStyle(.plain)
    }

    private var sleepDurationText: String {
        guard let start = entry.sleepStart, let end = entry.sleepEnd, end > start else {
            return "0h 0m"
        }
        let minutes = Int(end.timeIntervalSince(start) / 60)
        return "\(minutes / 60)h \(minutes % 60)m"
    }

    private var moodSlotLabel: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 11 { return "Arrival" }
        if hour < 15 { return "Midday" }
        return "Departure"
    }

    private func applySupplementaryNotes() {
        var segments: [String] = []
        if entry.entryType == .sleep {
            segments.append("position=\(sleepPosition)")
        }
        if entry.entryType == .arrival || entry.entryType == .departure {
            if !relationship.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                segments.append("relationship=\(relationship)")
            }
            segments.append("idVerified=\(idVerified)")
        }
        if concernEnabled && !concernText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            segments.append("concern=\(concernText)")
        }
        if !segments.isEmpty {
            let suffix = segments.joined(separator: ";")
            if entry.notes.isEmpty {
                entry.notes = suffix
            } else {
                entry.notes += ";\(suffix)"
            }
        }
    }
}

