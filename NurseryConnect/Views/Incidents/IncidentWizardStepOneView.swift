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
    @State private var childSearchText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                DisclosureGroup(isExpanded: $showComplianceNote) {
                    Text("The date and time of this report is automatically captured from your device and cannot be manually altered. All incidents must be reported to parents on the same day (EYFS statutory requirement).")
                        .font(.ncCaption)
                        .foregroundStyle(Color.textPrimary.opacity(0.9))
                } label: {
                    Text("EYFS Compliance Note")
                        .font(.ncHeadline)
                        .foregroundStyle(Color.textPrimary)
                }
                .padding(Spacing.lg)
                .background(
                    LinearGradient(
                        colors: [
                            Color.ncPrimary.opacity(0.2),
                            Color.white.opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                        .stroke(Color.ncPrimaryPressed.opacity(0.65), lineWidth: 1.4)
                }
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

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Label("Location", systemImage: "mappin.and.ellipse")
                        .font(.ncCaption)
                        .foregroundStyle(Color.textPrimary)
                    TextField("Location", text: $incidentViewModel.incidentLocation)
                        .textInputAutocapitalization(.sentences)
                        .disableAutocorrection(false)
                        .font(.ncBody)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemBackground))
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.field, style: .continuous)
                                .stroke(Color.textSecondary.opacity(0.35), lineWidth: 1)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: Radius.field, style: .continuous))
                        .accessibilityIdentifier("IncidentLocationField")
                }
                .padding(Spacing.lg)
                .ncGlassCard()

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .center, spacing: Spacing.sm) {
                        Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                            .font(.ncCaption)
                            .foregroundStyle(Color.textPrimary.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                        TimestampComplianceInfoButton()
                    }
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                            .font(.ncCaption)
                            .foregroundStyle(Color.textPrimary.opacity(0.85))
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
                ScrollView {
                    VStack(spacing: Spacing.sm) {
                        ForEach(filteredChildren, id: \.id) { child in
                            Button {
                                incidentViewModel.selectedChildId = child.id
                                showChildSheet = false
                            } label: {
                                HStack(spacing: Spacing.md) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(child.preferredName)
                                            .font(.ncSubheadline)
                                            .foregroundStyle(Color.textPrimary)
                                        if child.fullName != child.preferredName {
                                            Text(child.fullName)
                                                .font(.ncCaption)
                                                .foregroundStyle(Color.textSecondary)
                                        }
                                    }
                                    Spacer()
                                    if incidentViewModel.selectedChildId == child.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.primaryTeal)
                                    }
                                }
                                .padding(Spacing.lg)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.systemBackground))
                                .overlay {
                                    RoundedRectangle(cornerRadius: Radius.field, style: .continuous)
                                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: Radius.field, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.md)
                    .padding(.bottom, Spacing.xl)
                }
                .navigationTitle("Select Child")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: $childSearchText, prompt: "Search child")
                .background(Color(.systemGroupedBackground))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { showChildSheet = false }
                    }
                }
            }
            .presentationDetents([.large])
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
                        Button("Close") { showCategorySheet = false }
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

    private var filteredChildren: [Child] {
        let search = childSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !search.isEmpty else { return childListViewModel.children }
        return childListViewModel.children.filter { child in
            child.preferredName.localizedCaseInsensitiveContains(search) ||
                child.fullName.localizedCaseInsensitiveContains(search)
        }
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

