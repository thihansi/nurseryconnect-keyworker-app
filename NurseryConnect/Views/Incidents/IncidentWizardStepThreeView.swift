//
//  IncidentWizardStepThreeView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 3 (interactive body map markers).
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - IncidentWizardStepThreeView

/// Step 3 of the incident wizard: places and annotates body map markers.
struct IncidentWizardStepThreeView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @Binding var bodyMapSide: BodySide

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                BodyMapView(side: $bodyMapSide, markers: incidentViewModel.markerDrafts) { point in
                    incidentViewModel.addMarker(normalizedPoint: point, side: bodyMapSide)
                }
                Button(role: .destructive) {
                    incidentViewModel.clearMarkers()
                } label: {
                    Text("Clear All Markers")
                        .frame(maxWidth: .infinity)
                }
                ForEach(incidentViewModel.markerDrafts) { marker in
                    VStack(alignment: .leading) {
                        Text("Marker \(marker.displayIndex)")
                            .font(.caption.weight(.semibold))
                        TextField("Note", text: bindingMarkerNote(marker.id))
                            .textFieldStyle(.roundedBorder)
                    }
                }
            }
        }
    }

    /// Creates a safe two-way binding for a marker note.
    /// - Parameter id: Marker identifier.
    /// - Returns: Binding into the view model marker draft list.
    private func bindingMarkerNote(_ id: UUID) -> Binding<String> {
        Binding(
            get: {
                incidentViewModel.markerDrafts.first(where: { $0.id == id })?.note ?? ""
            },
            set: { newValue in
                incidentViewModel.updateMarkerNote(id: id, note: newValue)
            }
        )
    }
}

#Preview {
    struct Holder: View {
        @State var side: BodySide = .front
        var body: some View {
            IncidentWizardStepThreeView(bodyMapSide: $side)
                .environmentObject(IncidentViewModel())
        }
    }
    return Holder()
        .padding()
}

