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
    @Binding var submitIssues: [String: String]
    @Binding var didAttemptSubmit: Bool
    @State private var showComplianceNote = false
    @State private var showChildSheet = false
    @State private var showCategorySheet = false
    @State private var childSearchText = ""
    @FocusState private var focusedField: FocusField?

    private enum FocusField: Hashable {
        case location
        case description
        case immediateAction
        case witness(Int)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IncidentUI.sectionSpacing) {
                complianceBanner
                childSelectorCard
                categorySelectorCard
                locationCard
                descriptionCard
                immediateActionCard
                witnessCard
                timestampCard
            }
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .simultaneousGesture(
            TapGesture().onEnded {
                dismissKeyboard()
            }
        )
        .background(Color.ncBackground)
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
                                        .font(.body.weight(.medium))
                                        .foregroundStyle(Color.ncTextPrimary)
                                        if child.fullName != child.preferredName {
                                            Text(child.fullName)
                                                .font(.caption)
                                                .foregroundStyle(Color.ncTextSecondary)
                                        }
                                    }
                                    Spacer()
                                    if incidentViewModel.selectedChildId == child.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.primaryTeal)
                                    }
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.ncSurface)
                                .overlay {
                                    RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                                        .stroke(Color.ncBorder, lineWidth: 1)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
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
                                    .foregroundStyle(Color.ncPrimary)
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

    private var complianceBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(Color.ncPrimary)
                Text("EYFS Compliance")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.ncTextPrimary)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showComplianceNote.toggle() }
                } label: {
                    Image(systemName: showComplianceNote ? "chevron.up" : "chevron.down")
                        .foregroundStyle(Color.ncPrimary)
                        .frame(minWidth: 44, minHeight: 44)
                }
            }
            if showComplianceNote {
                Text("The date and time of this report is automatically captured from your device and cannot be manually altered. All incidents must be reported to parents on the same day (EYFS statutory requirement).")
                    .font(.caption)
                    .foregroundStyle(Color.ncTextSecondary)
            }
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .background(Color.ncPrimaryLight)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.ncPrimary)
                .frame(width: 3)
        }
        .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
        .shadow(
            color: IncidentUI.sharedShadowColor,
            radius: IncidentUI.sharedShadowRadius,
            x: IncidentUI.sharedShadowX,
            y: IncidentUI.sharedShadowY
        )
    }

    private var childSelectorCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            requiredLabel("CHILD")
            Button {
                dismissKeyboard()
                showChildSheet = true
            } label: {
                HStack {
                    Text(selectedChildTitle.isEmpty ? "Select a child" : selectedChildTitle)
                        .font(.body.weight(.medium))
                        .foregroundStyle(selectedChildTitle.isEmpty ? Color.ncTextSecondary : Color.ncTextPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundStyle(Color.ncPrimary)
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(Color.ncSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                        .stroke(borderColor(for: "child"), lineWidth: borderWidth(for: "child"))
                )
                .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("IncidentChildPicker")
            inlineError(for: "child")
        }
        .cardContainer()
    }

    private var categorySelectorCard: some View {
        let isSafeguarding = incidentViewModel.selectedCategory == .safeguardingConcern
        return VStack(alignment: .leading, spacing: 10) {
            requiredLabel("CATEGORY")
            Button {
                dismissKeyboard()
                showCategorySheet = true
            } label: {
                HStack {
                    Text(selectedCategoryTitle.isEmpty ? "Select category" : selectedCategoryTitle)
                        .font(.body.weight(.medium))
                        .foregroundStyle(selectedCategoryTitle.isEmpty ? Color.ncTextSecondary : Color.ncTextPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundStyle(Color.ncPrimary)
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                        .stroke(borderColor(for: "category"), lineWidth: borderWidth(for: "category"))
                )
                .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("IncidentCategoryPicker")

            if let category = incidentViewModel.selectedCategory {
                Text(category.displayDescription)
                    .font(.caption)
                    .foregroundStyle(Color.ncTextSecondary)
                if isSafeguarding {
                    Text("⚠ Safeguarding — Escalate immediately")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.ncDanger)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.ncDanger.opacity(0.15), in: Capsule())
                }
            }
            inlineError(for: "category")
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .background(isSafeguarding ? Color(hex: "#FFF5F6") : Color.ncSurface)
        .overlay(alignment: .leading) {
            if isSafeguarding {
                Rectangle().fill(Color.ncDanger).frame(width: 3)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous)
                .stroke(Color.ncBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
        .shadow(
            color: IncidentUI.sharedShadowColor,
            radius: IncidentUI.sharedShadowRadius,
            x: IncidentUI.sharedShadowX,
            y: IncidentUI.sharedShadowY
        )
    }

    private var locationCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            requiredLabel("LOCATION")
            HStack(spacing: 8) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundStyle(Color.ncPrimary)
                TextField("e.g. Main Hall, Outdoor Area", text: $incidentViewModel.incidentLocation)
                    .font(.body)
                    .foregroundStyle(Color.ncTextPrimary)
                    .textInputAutocapitalization(.sentences)
                    .disableAutocorrection(false)
                    .focused($focusedField, equals: .location)
                    .submitLabel(.next)
                    .onSubmit {
                        focusNextField()
                    }
            }
            .padding(.horizontal, 12)
            .frame(height: 44)
            .background(Color.ncSurface)
            .overlay(
                RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                    .stroke(locationBorderColor, lineWidth: focusedField == .location ? 1.5 : borderWidth(for: "location"))
            )
            .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
            .accessibilityIdentifier("IncidentLocationField")
            inlineError(for: "location")
        }
        .cardContainer()
    }

    private var descriptionCard: some View {
        textEditorCard(
            label: "DESCRIPTION",
            key: "description",
            text: $incidentViewModel.incidentDescription,
            focus: .description
        )
    }

    private var immediateActionCard: some View {
        textEditorCard(
            label: "IMMEDIATE ACTION",
            key: "immediateAction",
            text: $incidentViewModel.immediateActionTaken,
            focus: .immediateAction
        )
    }

    private var witnessCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("WITNESSES")
            ForEach(incidentViewModel.witnessNames.indices, id: \.self) { index in
                TextField("Witness \(index + 1)", text: bindingWitness(index))
                    .font(.body)
                    .foregroundStyle(Color.ncTextPrimary)
                    .focused($focusedField, equals: .witness(index))
                    .submitLabel(index == incidentViewModel.witnessNames.indices.last ? .done : .next)
                    .onSubmit {
                        if index == incidentViewModel.witnessNames.indices.last {
                            dismissKeyboard()
                        } else {
                            focusedField = .witness(index + 1)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(Color.ncSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                            .stroke(Color.ncBorder, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
                    .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
            }
            Button {
                incidentViewModel.addWitnessRow()
            } label: {
                Label("Add Witness", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.ncPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .overlay(
                        RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                            .stroke(Color.ncPrimary, lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
            }
            .buttonStyle(.plain)
        }
        .cardContainer()
    }

    private var timestampCard: some View {
        HStack(spacing: 8) {
            Text("Reported at \(incidentViewModel.reportAnchorTime.ncFormattedDateTime()) — cannot be changed")
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(Color.ncTextSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            TimestampComplianceInfoButton()
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .cardContainer()
    }

    private func textEditorCard(
        label: String,
        key: String,
        text: Binding<String>,
        focus: FocusField
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                requiredLabel(label)
                Spacer()
                Text("\(text.wrappedValue.count) / 500")
                    .font(.caption)
                    .foregroundStyle(Color.ncTextSecondary)
            }
            TextEditor(text: text)
                .font(.body)
                .foregroundStyle(Color.ncTextPrimary)
                .frame(minHeight: 80)
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(Color.ncSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                        .stroke(editorBorderColor(key: key, focus: focus), lineWidth: focusedField == focus ? 1.5 : borderWidth(for: key))
                )
                .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
                .focused($focusedField, equals: focus)
                .overlay(alignment: .topLeading) {
                    if text.wrappedValue.isEmpty {
                        Text("Describe what happened, when you noticed it, and the child's reaction...")
                            .font(.subheadline)
                            .foregroundStyle(Color.ncTextSecondary)
                            .padding(.top, 16)
                            .padding(.leading, 14)
                            .allowsHitTesting(false)
                    }
                }
            inlineError(for: key)
        }
        .cardContainer()
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(0.8)
            .foregroundStyle(Color.ncTextSecondary)
    }

    private func requiredLabel(_ text: String) -> some View {
        HStack(spacing: 2) {
            sectionLabel(text)
            Text("*")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.ncDanger)
        }
    }

    private func inlineError(for key: String) -> some View {
        Group {
            if didAttemptSubmit, let message = submitIssues[key] {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Color.ncDanger)
            }
        }
    }

    private func borderColor(for key: String) -> Color {
        if didAttemptSubmit, submitIssues[key] != nil { return .ncDanger }
        return .ncBorder
    }

    private func borderWidth(for key: String) -> CGFloat {
        didAttemptSubmit && submitIssues[key] != nil ? 1.5 : 1
    }

    private var locationBorderColor: Color {
        if focusedField == .location { return .ncBorderFocus }
        return borderColor(for: "location")
    }

    private func editorBorderColor(key: String, focus: FocusField) -> Color {
        if focusedField == focus { return .ncBorderFocus }
        return borderColor(for: key)
    }

    private func focusNextField() {
        switch focusedField {
        case .location:
            focusedField = .description
        case .description:
            focusedField = .immediateAction
        case .immediateAction:
            if incidentViewModel.witnessNames.isEmpty {
                dismissKeyboard()
            } else {
                focusedField = .witness(0)
            }
        case let .witness(index):
            if index < incidentViewModel.witnessNames.count - 1 {
                focusedField = .witness(index + 1)
            } else {
                dismissKeyboard()
            }
        case .none:
            break
        }
    }

    private func dismissKeyboard() {
        focusedField = nil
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
            Text("Witnesses")
                .ncLabelStyle()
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

private struct IncidentCardContainerModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, IncidentUI.cardHorizontalPadding)
            .padding(.vertical, IncidentUI.cardVerticalPadding)
            .background(Color.ncSurface)
            .overlay(
                RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous)
                    .stroke(Color.ncBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
            .shadow(
                color: Color.black.opacity(0.08),
                radius: 10,
                x: 0,
                y: 4
            )
    }
}

private extension View {
    func cardContainer() -> some View {
        modifier(IncidentCardContainerModifier())
    }
}

#Preview {
    NavigationStack {
        IncidentWizardStepOneView(submitIssues: .constant([:]), didAttemptSubmit: .constant(false))
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}

