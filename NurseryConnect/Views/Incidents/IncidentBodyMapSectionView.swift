//
//  IncidentBodyMapSectionView.swift
//  NurseryConnect
//
//  Purpose: Renders a read-only incident body map with persisted markers.
//  Created by Thihansi Gunawardena on 2026-04-03.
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
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Body map")
                .font(.ncSubheadline)
            Picker("Side", selection: $side) {
                ForEach(BodySide.allCases, id: \.self) { side in
                    Text(side.displayTitle).tag(side)
                }
            }
            .pickerStyle(.segmented)
            GeometryReader { proxy in
                ZStack {
                    BodyMapIllustration(side: side)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    ForEach(markers.filter { $0.bodySide == side }, id: \.id) { marker in
                        PinShapeReadOnly(color: pinColor(for: marker))
                            .position(
                                x: CGFloat(marker.xPosition) * proxy.size.width,
                                y: CGFloat(marker.yPosition) * proxy.size.height - 11
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .aspectRatio(0.55, contentMode: .fit)
            ForEach(markers, id: \.id) { marker in
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("Marker \(markerNumber(for: marker)) — \(marker.bodySide?.displayTitle ?? "")")
                        .font(.ncCaption)
                    Text(marker.note.isEmpty ? "No note" : marker.note)
                        .font(.ncCaption)
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
        .padding()
        .ncGlassCard()
    }

    /// Derives the display order for a marker from the persisted list.
    private func markerNumber(for marker: BodyMapMarker) -> String {
        if let index = markers.firstIndex(where: { $0.id == marker.id }) {
            return "\(index + 1)"
        }
        return "—"
    }
}

private struct PinShapeReadOnly: View {
    let color: Color

    var body: some View {
        Path { path in
            let rect = CGRect(x: 0, y: 0, width: 14, height: 22)
            let circleHeight = rect.height * 0.64
            path.addEllipse(in: CGRect(x: rect.midX - 7, y: 0, width: 14, height: circleHeight))
            path.move(to: CGPoint(x: rect.midX - 4.5, y: circleHeight - 1))
            path.addLine(to: CGPoint(x: rect.midX + 4.5, y: circleHeight - 1))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.closeSubpath()
        }
        .fill(color.opacity(0.85))
        .frame(width: 14, height: 22)
        .overlay(alignment: .top) {
            Circle()
                .fill(.white)
                .frame(width: 5, height: 5)
                .offset(y: 5)
        }
        .shadow(color: color.opacity(0.45), radius: 5, x: 0, y: 3)
    }
}

private extension IncidentBodyMapSectionView {
    func pinColor(for marker: BodyMapMarker) -> Color {
        guard let category = marker.incidentReport?.incidentCategory else { return .orange }
        switch category {
        case .safeguardingConcern, .allergicReaction:
            return .red
        default:
            return .orange
        }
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

