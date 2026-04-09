//
//  ChildDailyHubView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftData
import SwiftUI

private enum ChildHubTab: String, CaseIterable {
    case today = "Today"
    case timeline = "Timeline"
    case profile = "Profile"
}

struct ChildDailyHubView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @Environment(AttendanceViewModel.self) private var attendanceViewModel

    @Query private var allEntries: [DiaryEntry]
    @State private var selectedTab: ChildHubTab = .today
    @State private var showAddEntry = false
    @State private var prefilledType: DiaryEntryType?
    @State private var prefilledMealSlot: MealSlot?

    init(child: Child) {
        self.child = child
        let childId = child.id
        _allEntries = Query(filter: #Predicate<DiaryEntry> { $0.childId == childId }, sort: \DiaryEntry.timestamp, order: .reverse)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Picker("View", selection: $selectedTab) {
                ForEach(ChildHubTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .font(.ncBody)
            .padding(.horizontal, LayoutConstants.horizontalPadding)
            .padding(.bottom, 8)
            content
        }
        .navigationTitle(child.preferredName)
        .navigationBarTitleDisplayMode(.large)
        .background(Color.ncBackground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 82)
        }
        .sheet(isPresented: $showAddEntry) {
            AddDiaryEntryView(
                modelContext: modelContext,
                child: child,
                initialType: prefilledType ?? .activity,
                prefilledEntryType: prefilledType,
                prefilledMealSlot: prefilledMealSlot
            )
        }
    }

    private var todaysEntries: [DiaryEntry] {
        let start = Calendar.current.startOfDay(for: Date())
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? Date()
        return allEntries.filter { $0.timestamp >= start && $0.timestamp < end }
    }

    private var content: some View {
        Group {
            switch selectedTab {
            case .today:
                ScrollView {
                    SmartTimetableView(child: child, entries: todaysEntries) { type, mealSlot in
                        prefilledType = type
                        prefilledMealSlot = mealSlot
                        showAddEntry = true
                    }
                    .padding(.horizontal, LayoutConstants.horizontalPadding)
                }
            case .timeline:
                if todaysEntries.isEmpty {
                    EmptyStateView(icon: "book.fill", title: "No entries yet today.", message: "Use Log Now to add the first entry.")
                } else {
                    List(todaysEntries, id: \.id) { entry in
                        DiaryEntryCard(entry: entry)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            case .profile:
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Allergies: \(child.allergies.isEmpty ? "None" : child.allergies.joined(separator: ", "))")
                        Text("Dietary notes: \(child.dietaryNotes)")
                        Text("Authorized collectors: \(child.authorizedCollectors.joined(separator: ", "))")
                        Text("Keyworker: \(child.keyworkerName)")
                        Text("Room: \(child.roomName)")
                        Text("Session: \(child.sessionStartTime) - \(child.sessionEndTime)")
                    }
                    .font(.ncBody)
                    .padding(LayoutConstants.horizontalPadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ChildAvatarView(name: child.preferredName.isEmpty ? child.fullName : child.preferredName, colorHex: child.profileColorHex, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(child.fullName).font(.title3.bold())
                    HStack {
                        Text(child.roomName).font(.ncCaption).padding(.horizontal, 8).padding(.vertical, 4).background(Color.cardBackground, in: Capsule())
                        Text(child.keyworkerName).font(.ncCaption).padding(.horizontal, 8).padding(.vertical, 4).background(Color.ncPrimary.opacity(0.14), in: Capsule())
                    }
                }
                Spacer()
            }
            if !child.allergies.isEmpty {
                Text("ALLERGY ALERT: \(child.allergies.joined(separator: ", "))")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.ncAlert)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.alertRed.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            }
            if let record = attendanceViewModel.todayRecord(for: child), let checkIn = record.checkInTime {
                Text("Checked in at \(DateFormatter.ncTime.string(from: checkIn)) by \(record.droppedOffBy)")
                    .font(.caption)
                    .foregroundStyle(Color.ncTextSecondary)
            }
        }
        .padding(LayoutConstants.horizontalPadding)
    }
}
