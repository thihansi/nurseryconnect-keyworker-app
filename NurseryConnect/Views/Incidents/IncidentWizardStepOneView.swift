//
//  IncidentWizardStepOneView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 1 (child, category, location, timestamp).
//  Created by Thihansi Gunawardena on 2026-04-16.
//

import SwiftData
import SwiftUI

// MARK: - IncidentWizardStepOneView

/// Step 1 of the incident wizard: selecting a child, category, and location.
struct IncidentWizardStepOneView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @State private var showComplianceNote = false
    @State private var showChildSheet = false
    @State private var showCategorySheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                DisclosureGroup("EYFS Compliance Note", isExpanded: $showComplianceNote) {
                    Text("The date and time of this report is automatically captured from your device and cannot be manually altered. All incidents must be reported to parents on the same day (EYFS statutory requirement).")
                        .font(.ncCaption)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(Spacing.lg)
                .ncGlassCard()

                NCPickerFormField(
                    title: "Child",
                    icon: "person.fill",
                    valueText: selectedChildTitle
                ) {
                    showChildSheet = true
                }
                .accessibilityIdentifier("IncidentChildPicker")

                NCPickerFormField(
                    title: "Category",
                    icon: "exclamationmark.bubble.fill",
                    valueText: selectedCategoryTitle
                ) {
                    showCategorySheet = true
                }
                .accessibilityIdentifier("IncidentCategoryPicker")

                if let category = incidentViewModel.selectedCategory {
                    Text(category.displayDescription)
                        .font(.ncCaption)
                        .foregroundStyle(Color.textSecondary)
                }

                NCTextFormField(
                    title: "Location",
                    icon: "mappin.and.ellipse",
                    placeholder: "Location (e.g. Garden area)",
                    text: $incidentViewModel.incidentLocation
                )
                    .accessibilityIdentifier("IncidentLocationField")

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .center, spacing: Spacing.sm) {
                        Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                            .font(.ncCaption)
                            .foregroundStyle(Color.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        TimestampComplianceInfoButton()
                    }
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                            .font(.ncCaption)
                            .foregroundStyle(Color.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        TimestampComplianceInfoButton()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
        .sheet(isPresented: $showChildSheet) {
            NavigationStack {
                List(childListViewModel.children, id: \.id) { child in
                    Button {
                        incidentViewModel.selectedChildId = child.id
                        showChildSheet = false
                    } label: {
                        HStack {
                            Text(child.preferredName)
                            Spacer()
                            if incidentViewModel.selectedChildId == child.id {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.primaryTeal)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .navigationTitle("Select Child")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        NCButton(title: "Close", icon: nil, variant: .ncGhost) { showChildSheet = false }
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showCategorySheet) {
            NavigationStack {
                List(IncidentCategory.allCases, id: \.self) { category in
                    Button {
                        incidentViewModel.selectedCategory = category
                        showCategorySheet = false
                    } label: {
                        HStack {
                            Text(category.displayTitle)
                            Spacer()
                            if incidentViewModel.selectedCategory == category {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.primaryTeal)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .navigationTitle("Select Category")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        NCButton(title: "Close", icon: nil, variant: .ncGhost) { showCategorySheet = false }
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private var bindingChild: Binding<UUID?> {
        Binding(
            get: { incidentViewModel.selectedChildId },
            set: { incidentViewModel.selectedChildId = $0 }
        )
    }

    private var bindingCategory: Binding<IncidentCategory?> {
        Binding(
            get: { incidentViewModel.selectedCategory },
            set: { incidentViewModel.selectedCategory = $0 }
        )
    }

    private var selectedChildTitle: String {
        guard let id = bindingChild.wrappedValue else { return "" }
        return childListViewModel.children.first(where: { $0.id == id })?.preferredName ?? ""
    }

    private var selectedCategoryTitle: String {
        bindingCategory.wrappedValue?.displayTitle ?? ""
    }
}

#Preview {
    NavigationStack {
        IncidentWizardStepOneView()
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}

