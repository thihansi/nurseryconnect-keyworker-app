//
//  AttendanceCheckInSheet.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

struct AttendanceCheckInSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AttendanceViewModel.self) private var attendanceViewModel

    let child: Child
    let onMarkedAbsent: () -> Void

    @State private var validationErrors: [String] = []
    @State private var absentReason = ""
    @State private var showingAbsentPrompt = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    allergyBanner
                    collectorSection
                    moodSection(
                        title: "Arrival mood",
                        selectedMood: Binding(
                            get: { attendanceViewModel.checkInMood },
                            set: { attendanceViewModel.checkInMood = $0 }
                        )
                    )
                    handoverNotesSection
                    if !validationErrors.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(validationErrors, id: \.self) { error in
                                Text("• \(error)")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.alertRed)
                            }
                        }
                    }
                    actions
                    Text("Check-in time will be recorded automatically and cannot be modified. (EYFS requirement)")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(LayoutConstants.horizontalPadding)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .presentationDetents([.medium, .large])
        .alert("Mark as absent", isPresented: $showingAbsentPrompt) {
            TextField("Reason", text: $absentReason)
            Button("Cancel", role: .cancel) {}
            Button("Confirm") {
                attendanceViewModel.markAbsent(child: child, reason: absentReason)
                onMarkedAbsent()
                dismiss()
            }
        } message: {
            Text("Enter a reason for today's absence.")
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ChildAvatarView(name: child.preferredName.isEmpty ? child.fullName : child.preferredName, colorHex: child.profileColorHex, size: 52)
            VStack(alignment: .leading) {
                Text(child.fullName).font(.headline.bold())
                Text(child.preferredName).font(.ncBody).foregroundStyle(Color.ncTextSecondary)
                Text(child.roomName)
                    .font(.ncCaption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.ncPrimary.opacity(0.14), in: Capsule())
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Close check-in sheet")
        }
    }

    @ViewBuilder
    private var allergyBanner: some View {
        if !child.allergies.isEmpty {
            Text("⚠️ Allergies: \(child.allergies.joined(separator: ", "))")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.ncAlert)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.alertRed.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Allergy alert: \(child.allergies.joined(separator: ", "))")
                .accessibilityAddTraits(.isStaticText)
        }
    }

    private var collectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Who dropped off?")
                .font(.headline)
            Text("Select an authorised collector or type a name")
                .font(.caption)
                .foregroundStyle(Color.ncTextSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(child.authorizedCollectors, id: \.self) { name in
                        Button(name) {
                            attendanceViewModel.checkInCollectorName = name
                            attendanceViewModel.checkInCollectorNotInList = false
                            attendanceViewModel.checkInCollectorIsAuthorized = true
                        }
                        .buttonStyle(
                            NCChipButtonStyle(
                                isSelected: attendanceViewModel.checkInCollectorName == name
                            )
                        )
                    }
                }
            }
            HStack {
                Divider()
                Text("or").font(.ncCaption).foregroundStyle(Color.ncTextSecondary)
                Divider()
            }
            TextField(
                "Enter name manually...",
                text: Binding(
                    get: { attendanceViewModel.checkInCollectorName },
                    set: { attendanceViewModel.checkInCollectorName = $0 }
                )
            )
                .textFieldStyle(.roundedBorder)
                .onChange(of: attendanceViewModel.checkInCollectorName) { _, newValue in
                    let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    attendanceViewModel.checkInCollectorNotInList = !trimmed.isEmpty && !child.authorizedCollectors.contains(trimmed)
                    attendanceViewModel.checkInCollectorIsAuthorized = !attendanceViewModel.checkInCollectorNotInList
                }
            if attendanceViewModel.checkInCollectorNotInList {
                Text("⚠️ This person is not on the authorised collectors list. Please verify their identity before accepting the child.")
                    .font(.caption)
                    .foregroundStyle(Color.ncWarning)
            }
        }
    }

    private var handoverNotesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Handover notes")
                .font(.headline)
            ZStack(alignment: .topLeading) {
                TextEditor(
                    text: Binding(
                        get: { attendanceViewModel.checkInHandoverNotes },
                        set: { attendanceViewModel.checkInHandoverNotes = $0 }
                    )
                )
                    .frame(height: 120)
                    .onChange(of: attendanceViewModel.checkInHandoverNotes) { _, newValue in
                        if newValue.count > 300 {
                            attendanceViewModel.checkInHandoverNotes = String(newValue.prefix(300))
                        }
                    }
                if attendanceViewModel.checkInHandoverNotes.isEmpty {
                    Text("Any notes from parent? (medication, sleep issues, dietary changes today...)")
                        .font(.caption)
                        .foregroundStyle(Color.ncTextSecondary)
                        .padding(.top, 8)
                        .padding(.leading, 5)
                }
            }
            Text("\(attendanceViewModel.checkInHandoverNotes.count)/300")
                .font(.caption)
                .foregroundStyle(Color.ncTextSecondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button("Mark as Absent") {
                showingAbsentPrompt = true
            }
            .buttonStyle(NCDestructiveButtonStyle())
            Button("Confirm Check-In") {
                validationErrors = attendanceViewModel.validateCheckIn()
                guard validationErrors.isEmpty else {
                    HapticManager.error()
                    return
                }
                attendanceViewModel.confirmCheckIn(for: child)
                HapticManager.success()
                dismiss()
            }
            .buttonStyle(NCPrimaryButtonStyle())
            .disabled(attendanceViewModel.checkInCollectorName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func moodSection(title: String, selectedMood: Binding<MoodRating>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MoodRating.allCases, id: \.self) { mood in
                        Button {
                            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                                selectedMood.wrappedValue = mood
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text(mood.emoji)
                                Text(label(for: mood)).font(.caption2.weight(.semibold))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .frame(minWidth: 74, minHeight: 44)
                        }
                        .buttonStyle(NCChipButtonStyle(isSelected: selectedMood.wrappedValue == mood))
                    }
                }
            }
        }
    }

    private func label(for mood: MoodRating) -> String {
        switch mood {
        case .happy: return "Happy"
        case .settled: return "Settled"
        case .unsettled: return "Unsettled"
        case .unwell: return "Unwell"
        case .upset: return "Upset"
        }
    }
}
