//
//  AttendanceCheckOutSheet.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

struct AttendanceCheckOutSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AttendanceViewModel.self) private var attendanceViewModel

    let child: Child
    let onAttendanceSaved: (String) -> Void
    private let relationshipOptions = ["Mother", "Father", "Guardian", "Grandparent", "Sibling", "Other"]
    @State private var validationErrors: [String] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        ChildAvatarView(name: child.preferredName.isEmpty ? child.fullName : child.preferredName, colorHex: child.profileColorHex, size: 52)
                        VStack(alignment: .leading) {
                            Text(child.fullName).font(.headline.bold())
                            Text(child.roomName).font(.ncCaption).foregroundStyle(Color.ncTextSecondary)
                        }
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark").frame(width: 44, height: 44)
                        }
                    }
                    collectorSection
                    relationshipSection
                    moodSection
                    Button("Confirm Check-Out") {
                        validationErrors = attendanceViewModel.validateCheckOut(for: child)
                        guard validationErrors.isEmpty else {
                            HapticManager.error()
                            return
                        }
                        let result = attendanceViewModel.confirmCheckOut(for: child)
                        switch result {
                        case let .success(message):
                            HapticManager.success()
                            onAttendanceSaved(message)
                            dismiss()
                        case let .failure(message):
                            HapticManager.error()
                            validationErrors = [message]
                        }
                    }
                    .buttonStyle(NCPrimaryButtonStyle())
                    .disabled(attendanceViewModel.checkOutCollectorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if !validationErrors.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(validationErrors, id: \.self) { error in
                                Text("• \(error)")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.alertRed)
                            }
                        }
                    }
                    Text("Departure time recorded automatically.")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(LayoutConstants.horizontalPadding)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .presentationDetents([.medium, .large])
    }

    private var collectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Who is collecting?").font(.headline)
            Text("Collector must be selected from authorised contacts.")
                .font(.caption)
                .foregroundStyle(Color.ncTextSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(child.authorizedCollectors, id: \.self) { name in
                        Button(name) {
                            attendanceViewModel.checkOutCollectorName = name
                        }
                        .buttonStyle(
                            NCChipButtonStyle(
                                isSelected: attendanceViewModel.checkOutCollectorName == name
                            )
                        )
                    }
                }
            }
        }
    }

    private var relationshipSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Relationship").font(.headline)
            Picker(
                "Relationship",
                selection: Binding(
                    get: { attendanceViewModel.checkOutCollectorRelationship },
                    set: { attendanceViewModel.checkOutCollectorRelationship = $0 }
                )
            ) {
                ForEach(relationshipOptions, id: \.self) { relation in
                    Text(relation).tag(relation)
                }
            }
            .pickerStyle(.menu)
        }
    }

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Departure mood").font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MoodRating.allCases, id: \.self) { mood in
                        Button {
                            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                                attendanceViewModel.checkOutMood = mood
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
                        .buttonStyle(NCChipButtonStyle(isSelected: attendanceViewModel.checkOutMood == mood))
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
