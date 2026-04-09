//
//  AddDiaryEntryView.swift
//  NurseryConnect
//
//  Purpose: Modal sheet to capture a new diary entry with validation.
//  Created by Thihansi Gunawardena on 2026-03-30.
//

import SwiftData
import SwiftUI

// MARK: - AddDiaryEntryView

/// Sheet used from quick log and the child diary screen.
struct AddDiaryEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var diaryViewModel: DiaryViewModel
    @State private var draft: DiaryEntryDraft
    @State private var validation: [String: String] = [:]
    @State private var warnings: [String] = []
    @State private var didAttemptSave = false
    @State private var isSaving = false
    @State private var showToast = false
    @State private var showMealAllergenConfirmation = false
    @State private var wellbeingPromptSelections: Set<String> = []
    @State private var showDuplicateWarning = false

    private let child: Child

    /// Creates the sheet bound to a specific child.
    /// - Parameters:
    ///   - modelContext: SwiftData context for persistence.
    ///   - child: Target profile.
    ///   - initialType: Starting diary type selection.
    init(
        modelContext: ModelContext,
        child: Child,
        initialType: DiaryEntryType,
        prefilledEntryType: DiaryEntryType? = nil,
        prefilledMealSlot: MealSlot? = nil
    ) {
        self.child = child
        _diaryViewModel = StateObject(wrappedValue: DiaryViewModel(childId: child.id, modelContext: modelContext))
        let entryType = prefilledEntryType ?? initialType
        var base = DiaryEntryDraft.empty(childId: child.id, entryType: entryType)
        base.mealSlot = prefilledMealSlot ?? base.mealSlot
        _draft = State(initialValue: base)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Logged at")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text(Date().ncFormattedDateTime())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        TimestampComplianceInfoButton()
                    }
                    Label("Time auto-recorded and cannot be changed. Required by EYFS statutory framework.", systemImage: "checkmark.shield.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.textSecondary)
                }

                Section("Entry type") {
                    Picker("Type", selection: $draft.entryType) {
                        ForEach(DiaryEntryType.allCases, id: \.self) { type in
                            Text(type.displayTitle).tag(type)
                        }
                    }
                    .onChange(of: draft.entryType) { _, newValue in
                        draft = DiaryEntryDraft.empty(childId: child.id, entryType: newValue)
                    }
                }

                Section("Details") {
                    if draft.entryType == .meal && !child.allergies.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Allergen alert").font(.headline).foregroundStyle(Color.alertRed)
                            Text(child.allergies.joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(Color.alertRed)
                            Toggle("I have confirmed this meal is safe for this child", isOn: $showMealAllergenConfirmation)
                                .font(.subheadline)
                        }
                    }
                    if draft.entryType == .wellbeing {
                        wellbeingPromptChips
                    }
                    AddDiaryEntryDynamicForm(
                        draft: $draft,
                        validation: validation,
                        showValidation: didAttemptSave,
                        child: child
                    )
                    if draft.entryType == .sleep, let start = draft.sleepStart, let end = draft.sleepEnd, end > start {
                        Text("Duration: \(durationText(from: start, to: end))")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.successGreen)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.successGreen.opacity(0.1), in: Capsule())
                    }
                }
                if didAttemptSave && (!validation.isEmpty || !warnings.isEmpty) {
                    Section("Please review") {
                        ForEach(validation.values.sorted(), id: \.self) { msg in
                            Text("• \(msg)").foregroundStyle(Color.alertRed)
                        }
                        ForEach(warnings, id: \.self) { msg in
                            Text("• \(msg)").foregroundStyle(Color.warningAmber)
                        }
                    }
                }
            }
            .navigationTitle("New diary entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save Entry") {
                        attemptSave()
                    }
                    .fontWeight(.semibold)
                    .accessibilityIdentifier("DiarySaveEntryButton")
                    .disabled(isSaving || (draft.entryType == .meal && !child.allergies.isEmpty && !showMealAllergenConfirmation))
                }
            }
        }
        .toast(isPresenting: $showToast, message: "Entry saved ✓", type: .success)
        .presentationDetents([.large])
        .alert("Possible duplicate entry", isPresented: $showDuplicateWarning) {
            Button("Cancel", role: .cancel) {}
            Button("Save anyway") {
                performSave()
            }
        } message: {
            Text("A similar entry was just recorded. Are you adding a duplicate?")
        }
    }

    /// Validates and persists the draft when possible.
    private func attemptSave() {
        didAttemptSave = true
        warnings = []
        validation = diaryViewModel.validateEntry(draft)
        if !validation.isEmpty {
            HapticManager.error()
            return
        }
        warnings = diaryViewModel.warningMessages(for: draft, showDuplicateWarning: &showDuplicateWarning)
        if showDuplicateWarning {
            return
        }
        performSave()
    }

    private func performSave() {
        isSaving = true
        let didSave = diaryViewModel.addEntry(draft)
        if didSave {
            HapticManager.success()
            showToast = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                isSaving = false
                dismiss()
            }
        } else {
            HapticManager.error()
            isSaving = false
        }
    }

    private var wellbeingPromptChips: some View {
        let prompts = [
            "Child settled well on arrival",
            "Child engaged well with peers",
            "Child appeared fatigued"
        ]
        return VStack(alignment: .leading, spacing: 8) {
            Text("Quick observations").font(.caption.weight(.semibold))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(prompts, id: \.self) { prompt in
                        Button(prompt) {
                            if wellbeingPromptSelections.contains(prompt) {
                                wellbeingPromptSelections.remove(prompt)
                                draft.details = draft.details.replacingOccurrences(of: "\(prompt)\n", with: "")
                            } else {
                                wellbeingPromptSelections.insert(prompt)
                                if !draft.details.contains(prompt) {
                                    draft.details += draft.details.isEmpty ? "\(prompt)\n" : "\(prompt)\n"
                                }
                            }
                        }
                        .buttonStyle(NCChipButtonStyle(isSelected: wellbeingPromptSelections.contains(prompt)))
                    }
                }
            }
        }
        .animation(.spring(response: 0.24, dampingFraction: 0.8), value: wellbeingPromptSelections)
    }

    private func durationText(from start: Date, to end: Date) -> String {
        let mins = Int(end.timeIntervalSince(start) / 60)
        return "\(mins / 60)h \(mins % 60)m"
    }
}

#Preview("AddDiaryEntryView") {
    Text("Run on device or open from Child Diary in simulator for a live preview with SwiftData.")
        .padding()
}
