//
//  ChildDiaryView.swift
//  NurseryConnect
//
//  Purpose: Diary timeline and read-only profile for one child.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-23
//

import SwiftData
import SwiftUI

// MARK: - ChildDiaryView

/// Tabbed experience for today’s diary and static profile data.
struct ChildDiaryView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @StateObject private var diaryViewModel: DiaryViewModel
    @State private var selectedSegment = 0
    @State private var entries: [DiaryEntry] = []
    @State private var isPresentingAddEntry = false

    init(child: Child, initialSegment: Int = 0) {
        self.child = child
        let clamped = min(max(initialSegment, 0), 1)
        _selectedSegment = State(initialValue: clamped)
        _diaryViewModel = StateObject(wrappedValue: DiaryViewModel(childId: child.id))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ChildDiaryHeaderView(child: child)
                Picker("Section", selection: $selectedSegment) {
                    Text("Today’s Diary").tag(0)
                    Text("Child Profile").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.vertical, LayoutConstants.verticalPadding)

                if selectedSegment == 0 {
                    ChildTodayDiarySectionView(entries: entries) {
                        isPresentingAddEntry = true
                    }
                } else {
                    ChildProfileSectionView(child: child)
                }
            }
            .padding(.bottom, 12)
        }
        .background(Color.softBackground)
        .navigationTitle(child.preferredName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .onAppear {
            diaryViewModel.bind(modelContext: modelContext)
            reloadEntries()
        }
        .sheet(isPresented: $isPresentingAddEntry, onDismiss: {
            reloadEntries()
        }) {
            AddDiaryEntryView(
                modelContext: modelContext,
                child: child,
                initialType: .activity
            )
        }
    }

    /// Reloads today’s diary rows from SwiftData.
    private func reloadEntries() {
        entries = diaryViewModel.fetchEntriesForChild()
    }
}

#Preview {
    NavigationStack {
        ChildDiaryView(
            child: Child(
                id: UUID(),
                fullName: "Thihansi Gunawardena",
                preferredName: "Thihansi",
                dateOfBirth: Date(),
                roomName: "Teddy Bear Room",
                profileColorHex: "#FF8AC6",
                allergies: [],
                dietaryNotes: "Vegetarian diet preferred",
                hasPhotographyConsent: true
            )
        )
    }
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
