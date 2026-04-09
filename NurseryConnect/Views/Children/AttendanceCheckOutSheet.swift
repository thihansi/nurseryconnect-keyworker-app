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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        ChildAvatarView(name: child.preferredName.isEmpty ? child.fullName : child.preferredName, colorHex: child.profileColorHex, size: 52)
                        VStack(alignment: .leading) {
                            Text(child.fullName).font(.headline.bold())
                            Text(child.roomName).font(.caption).foregroundStyle(Color.textSecondary)
                        }
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark").frame(width: 44, height: 44)
                        }
                    }
                    collectorSection
                    moodSection
                    Button("Confirm Check-Out") {
                        attendanceViewModel.confirmCheckOut(for: child)
                        HapticManager.success()
                        dismiss()
                    }
                    .buttonStyle(NCPrimaryButtonStyle())
                    Text("Departure time recorded automatically.")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(LayoutConstants.horizontalPadding)
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var collectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Who is collecting?").font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(child.authorizedCollectors, id: \.self) { name in
                        Button(name) {
                            attendanceViewModel.checkOutCollectorName = name
                        }
                        .buttonStyle(NCSecondaryButtonStyle())
                    }
                }
            }
            TextField(
                "Enter name manually...",
                text: Binding(
                    get: { attendanceViewModel.checkOutCollectorName },
                    set: { attendanceViewModel.checkOutCollectorName = $0 }
                )
            )
                .textFieldStyle(.roundedBorder)
            if !attendanceViewModel.checkOutCollectorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !child.authorizedCollectors.contains(attendanceViewModel.checkOutCollectorName.trimmingCharacters(in: .whitespacesAndNewlines)) {
                Text("⚠️ This person is not on the authorised collectors list. Please verify their identity before collection.")
                    .font(.caption)
                    .foregroundStyle(Color.warningAmber)
            }
        }
    }

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Departure mood").font(.headline)
            HStack {
                ForEach(MoodRating.allCases, id: \.self) { mood in
                    Button {
                        attendanceViewModel.checkOutMood = mood
                    } label: {
                        VStack(spacing: 2) {
                            Text(mood.emoji)
                            Text(label(for: mood)).font(.caption2)
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(attendanceViewModel.checkOutMood == mood ? Color.primaryTeal.opacity(0.2) : Color.clear, in: Capsule())
                    }
                    .buttonStyle(.plain)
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
