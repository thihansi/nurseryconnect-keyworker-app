//
//  IncidentWizardStepTwoView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 2 (incident narrative, immediate actions, witnesses).
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - IncidentWizardStepTwoView

/// Step 2 of the incident wizard: captures incident details and witnesses.
struct IncidentWizardStepTwoView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @ScaledMetric(relativeTo: .body) private var textEditorMinHeight: CGFloat = 120

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Description")
                    .font(.headline.weight(.semibold))
                TextEditor(text: $incidentViewModel.incidentDescription)
                    .frame(minHeight: textEditorMinHeight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.textSecondary.opacity(0.2))
                    )
                    .accessibilityIdentifier("IncidentDescriptionField")
                Text("Immediate action taken")
                    .font(.headline.weight(.semibold))
                TextEditor(text: $incidentViewModel.immediateActionTaken)
                    .frame(minHeight: textEditorMinHeight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.textSecondary.opacity(0.2))
                    )
                    .accessibilityIdentifier("IncidentImmediateField")
                witnessEditor
            }
        }
    }

    private var witnessEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Witnesses")
                .font(.headline.weight(.semibold))
            ForEach(incidentViewModel.witnessNames.indices, id: \.self) { index in
                TextField("Witness name", text: bindingWitness(index))
                    .textFieldStyle(.roundedBorder)
            }
            Button {
                incidentViewModel.addWitnessRow()
            } label: {
                Text("Add Witness")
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

#Preview {
    IncidentWizardStepTwoView()
        .padding()
        .environmentObject(IncidentViewModel())
}

