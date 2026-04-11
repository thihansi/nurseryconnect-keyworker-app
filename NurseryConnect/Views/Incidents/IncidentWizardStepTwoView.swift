//
//  IncidentWizardStepTwoView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 2 (incident narrative, immediate actions, witnesses).
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - IncidentWizardStepTwoView

/// Step 2 of the incident wizard: captures incident details and witnesses.
struct IncidentWizardStepTwoView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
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
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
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

#Preview {
    IncidentWizardStepTwoView()
        .padding()
        .environmentObject(IncidentViewModel())
}

