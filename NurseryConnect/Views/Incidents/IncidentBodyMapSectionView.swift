//
//  IncidentBodyMapSectionView.swift
//  NurseryConnect
//
//  Purpose: Renders a read-only incident body map with persisted markers.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - IncidentBodyMapSectionView

/// Displays the body silhouette and marker notes for an incident.
struct IncidentBodyMapSectionView: View {
    /// Persisted markers to render.
    let markers: [BodyMapMarker]
    /// Selected body side for filtering markers.
    @Binding var side: BodySide

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Body map")
                .font(.headline.weight(.semibold))
            Picker("Side", selection: $side) {
                ForEach(BodySide.allCases, id: \.self) { side in
                    Text(side.displayTitle).tag(side)
                }
            }
            .pickerStyle(.segmented)
            GeometryReader { proxy in
                ZStack {
                    BodySilhouetteShape(side: side)
                        .stroke(Color.textSecondary.opacity(0.6), lineWidth: 2)
                        .background(
                            BodySilhouetteShape(side: side)
                                .fill(Color.primaryTeal.opacity(0.08))
                        )
                    ForEach(markers.filter { $0.bodySide == side }, id: \.id) { marker in
                        Text(markerNumber(for: marker))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 22, height: 22)
                            .background(Color.alertRed)
                            .clipShape(Circle())
                            .position(
                                x: CGFloat(marker.xPosition) * proxy.size.width,
                                y: CGFloat(marker.yPosition) * proxy.size.height
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .aspectRatio(0.55, contentMode: .fit)
            ForEach(markers, id: \.id) { marker in
                VStack(alignment: .leading, spacing: 4) {
                    Text("Marker \(markerNumber(for: marker)) — \(marker.bodySide?.displayTitle ?? "")")
                        .font(.caption.weight(.semibold))
                    Text(marker.note.isEmpty ? "No note" : marker.note)
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
        .padding()
        .ncCardStyle()
    }

    /// Derives the display order for a marker from the persisted list.
    private func markerNumber(for marker: BodyMapMarker) -> String {
        if let index = markers.firstIndex(where: { $0.id == marker.id }) {
            return "\(index + 1)"
        }
        return "—"
    }
}

#Preview {
    struct Holder: View {
        @State var side: BodySide = .front
        var body: some View {
            IncidentBodyMapSectionView(markers: [], side: $side)
        }
    }
    return Holder()
        .padding()
}

