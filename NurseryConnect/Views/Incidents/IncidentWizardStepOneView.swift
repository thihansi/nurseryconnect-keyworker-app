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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Child", selection: bindingChild) {
                    Text("Select child").tag(Optional<UUID>.none)
                    ForEach(childListViewModel.children, id: \.id) { child in
                        Text(child.preferredName).tag(Optional(child.id))
                    }
                }
                .accessibilityIdentifier("IncidentChildPicker")
                Picker("Category", selection: bindingCategory) {
                    Text("Select category").tag(Optional<IncidentCategory>.none)
                    ForEach(IncidentCategory.allCases, id: \.self) { category in
                        Text(category.displayTitle).tag(Optional(category))
                    }
                }
                .accessibilityIdentifier("IncidentCategoryPicker")
                if let category = incidentViewModel.selectedCategory {
                    Text(category.displayDescription)
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                    if category == .allergicReaction {
                        Text("For severe allergic reactions (anaphylaxis): administer EpiPen if prescribed and call 999 immediately before completing this form.")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.alertRed)
                            .padding(10)
                            .background(Color.alertRed.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    }
                    if category == .safeguardingConcern {
                        Text("For safeguarding concerns: contact the Designated Safeguarding Lead immediately. Do not discuss with other staff.")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.warningAmber)
                            .padding(10)
                            .background(Color.warningAmber.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                if let selectedId = incidentViewModel.selectedChildId,
                   let selectedChild = childListViewModel.children.first(where: { $0.id == selectedId }),
                   !selectedChild.allergies.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(selectedChild.allergies, id: \.self) { allergy in
                                Text(allergy)
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.alertRed.opacity(0.14), in: Capsule())
                                    .foregroundStyle(Color.alertRed)
                            }
                        }
                    }
                }
                TextField("Location (e.g. Garden area)", text: $incidentViewModel.incidentLocation)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("IncidentLocationField")
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .center, spacing: 8) {
                        Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        TimestampComplianceInfoButton()
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        TimestampComplianceInfoButton()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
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
}

#Preview {
    NavigationStack {
        IncidentWizardStepOneView()
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}

