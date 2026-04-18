//
//  IncidentWizardStepThreeView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 3 (interactive body map markers).
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - IncidentWizardStepThreeView

/// Step 3 of the incident wizard: places and annotates body map markers.
struct IncidentWizardStepThreeView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @Binding var bodyMapSide: BodySide
    @State private var showHint = !UserDefaults.standard.bool(forKey: "HasSeenBodyMapHint")

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                BodyMapView(
                    side: $bodyMapSide,
                    markers: incidentViewModel.markerDrafts,
                    onTapNormalized: { point in
                        incidentViewModel.addMarker(normalizedPoint: point, side: bodyMapSide)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showHint = false
                        UserDefaults.standard.set(true, forKey: "HasSeenBodyMapHint")
                    }
                )
                .overlay(alignment: .top) {
                    if showHint {
                        Text("Tap on the body diagram to mark the location of the injury")
                            .font(.subheadline)
                            .padding(8)
                            .background(Color.ncSurface)
                            .clipShape(RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous))
                            .padding(.top, 8)
                    }
                }
                Button {
                    incidentViewModel.clearMarkers(for: bodyMapSide)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    Label("Clear All Markers", systemImage: "trash")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            LinearGradient(
                                colors: [Color.ncDanger, Color.ncDanger.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: IncidentUI.inputCornerRadius, style: .continuous)
                                .stroke(Color.ncDanger.opacity(0.35), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                ForEach(incidentViewModel.markerDrafts) { marker in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(markerColor)
                            Text("\(markerBodyZone(marker)) - \(marker.side.displayTitle)")
                                .font(.ncSubheadline)
                            Spacer()
                        }
                        NCTextFormField(
                            title: "Marker note",
                            icon: "note.text",
                            placeholder: "Add marker note",
                            text: bindingMarkerNote(marker.id)
                        )
                    }
                    .padding(IncidentUI.cardVerticalPadding)
                    .background(Color.ncSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous)
                            .stroke(Color.ncBorder, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
                    .contextMenu {
                        Button("Edit Note") {}
                        Button("Remove Marker", role: .destructive) {
                            incidentViewModel.markerDrafts.removeAll { $0.id == marker.id }
                        }
                    }
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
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

    private var markerColor: Color {
        isRedPinCategory ? .alertRed : .warningAmber
    }

    private var isRedPinCategory: Bool {
        switch incidentViewModel.selectedCategory {
        case .safeguardingConcern, .allergicReaction:
            return true
        default:
            return false
        }
    }

    private func markerBodyZone(_ marker: BodyMapMarkerDraft) -> String {
        let horizontal = marker.side == .back ? (1 - marker.xPosition) : marker.xPosition
        switch marker.yPosition {
        case ..<0.22: return "Head / Neck"
        case ..<0.5: return horizontal < 0.5 ? "Left upper body" : "Right upper body"
        case ..<0.75: return horizontal < 0.5 ? "Left torso / arm" : "Right torso / arm"
        default: return horizontal < 0.5 ? "Left leg / foot" : "Right leg / foot"
        }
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

