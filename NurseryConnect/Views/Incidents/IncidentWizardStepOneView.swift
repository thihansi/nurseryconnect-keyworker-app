//
//  IncidentWizardStepOneView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 1 (child/category/location plus incident details/witnesses).
//  Created by Thihansi Gunawardena on 2026-04-16.
//

import SwiftData
import SwiftUI

// MARK: - IncidentWizardStepOneView

/// Step 1 of the incident wizard: captures basics and incident details.
struct IncidentWizardStepOneView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @State private var showComplianceNote = false
    @State private var showChildSheet = false
    @State private var showCategorySheet = false
    @State private var childSearchText = ""
    @State private var meshPhase: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                complianceNoteCard
                basicsSection

                NCTextEditorFormField(
                    title: "Description",
                    icon: "text.alignleft",
                    placeholder: "Describe what happened...",
                    text: $incidentViewModel.incidentDescription,
                    limit: 500,
                    accessibilityIdentifier: "IncidentDescriptionField"
                )

                NCTextEditorFormField(
                    title: "Immediate action taken",
                    icon: "cross.case.fill",
                    placeholder: "Describe action taken immediately...",
                    text: $incidentViewModel.immediateActionTaken,
                    limit: 500,
                    accessibilityIdentifier: "IncidentImmediateField"
                )

                witnessEditor

                HStack(alignment: .center, spacing: Spacing.sm) {
                    Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                        .font(.ncCaption)
                        .foregroundStyle(Color.textPrimary.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .truncationMode(.tail)
                    TimestampComplianceInfoButton()
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(Color.white.opacity(0.55), in: Capsule())
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
            .padding(.top, Spacing.md)
        }
        .scrollContentBackground(.hidden)
        .background { backgroundLayer }
        .onAppear {
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: true)) {
                meshPhase = 1
            }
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

    private var complianceNoteCard: some View {
        DisclosureGroup(isExpanded: $showComplianceNote) {
            Text("The date and time of this report is automatically captured from your device and cannot be manually altered. All incidents must be reported to parents on the same day (EYFS statutory requirement).")
                .font(.ncCaption)
                .foregroundStyle(Color.textPrimary.opacity(0.9))
        } label: {
            sectionHeader(icon: "checkmark.shield.fill", label: "EYFS COMPLIANCE", accentHex: "#A898FF")
        }
        .padding(Spacing.lg)
        .background(
            LinearGradient(
                colors: [
                    Color(hex: "#A898FF").opacity(0.20),
                    Color.white.opacity(0.35)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .stroke(Color(hex: "#A898FF").opacity(0.35), lineWidth: 1.2)
        }
        .shadow(color: Color(hex: "#A898FF").opacity(0.12), radius: 10, x: 0, y: 5)
    }

    private var basicsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            sectionHeader(icon: "slider.horizontal.3", label: "BASICS & DETAILS", accentHex: "#A898FF")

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
                    .diaryLightField()
                    .accessibilityIdentifier("IncidentLocationField")
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .ncLiquidGlassCard()
    }

    private var backgroundLayer: some View {
        GeometryReader { geo in
            ZStack {
                Color(hex: "#EEF0FF")

                LinearGradient(
                    colors: [
                        Color(hex: "#F3F4FF").opacity(0.90),
                        Color(hex: "#EEF0FF").opacity(0.80)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#FF8AC6").opacity(0.30), .clear],
                        center: .center, startRadius: 0, endRadius: 160
                    ))
                    .frame(width: 320, height: 320)
                    .blur(radius: 60)
                    .position(
                        x: geo.size.width * 0.14 + meshPhase * 18,
                        y: geo.size.height * 0.12 + meshPhase * 12
                    )
                    .allowsHitTesting(false)

                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#A898FF").opacity(0.24), .clear],
                        center: .center, startRadius: 0, endRadius: 170
                    ))
                    .frame(width: 340, height: 340)
                    .blur(radius: 60)
                    .position(
                        x: geo.size.width * 0.86 - meshPhase * 14,
                        y: geo.size.height * 0.35 - meshPhase * 10
                    )
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private func sectionHeader(icon: String, label: String, accentHex: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color(hex: accentHex))
                .frame(width: 30, height: 30)
                .background(Color(hex: accentHex).opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(Color(hex: accentHex).opacity(0.22), lineWidth: 1)
                )

            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color(hex: "#6B74A8"))
                .tracking(1.4)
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

    private var witnessEditor: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            sectionHeader(icon: "person.2.fill", label: "WITNESSES", accentHex: "#6DD0FF")
            ForEach(incidentViewModel.witnessNames.indices, id: \.self) { index in
                NCTextFormField(
                    title: "Witness \(index + 1)",
                    icon: "person.2.fill",
                    placeholder: "Witness name",
                    text: bindingWitness(index)
                )
            }

            NCButton(title: "Add Witness", icon: "plus", variant: .ncSecondary) {
                incidentViewModel.addWitnessRow()
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .ncLiquidGlassCard()
    }

    /// Creates a safe two-way binding for a witness row.
    /// - Parameter index: Index of the witness field.
    /// - Returns: Binding into the view model witness array.
    private func bindingWitness(_ index: Int) -> Binding<String> {
        Binding(
            get: {
                guard incidentViewModel.witnessNames.indices.contains(index) else {
                    return ""
                }
                return incidentViewModel.witnessNames[index]
            },
            set: { newValue in
                guard incidentViewModel.witnessNames.indices.contains(index) else {
                    return
                }
                incidentViewModel.witnessNames[index] = newValue
            }
        )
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

