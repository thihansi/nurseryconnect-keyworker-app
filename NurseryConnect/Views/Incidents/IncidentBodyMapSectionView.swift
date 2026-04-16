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
    private let diagramSize = CGSize(width: 375, height: 600)
    private let sourceBodyImageSize = CGSize(width: 451, height: 1024)
    private let bodyVisualScale: CGFloat = 0.78
    private let backgroundGray = Color(hex: "#F4F5FA")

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
            .tint(Color(hex: "#7B6EF6"))
            GeometryReader { proxy in
                let scale = min(proxy.size.width / diagramSize.width, proxy.size.height / diagramSize.height)
                let renderedSize = CGSize(width: diagramSize.width * scale, height: diagramSize.height * scale)
                let imageRect = bodyImageRect(in: renderedSize)
                let origin = CGPoint(
                    x: (proxy.size.width - renderedSize.width) / 2,
                    y: (proxy.size.height - renderedSize.height) / 2
                )

                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(backgroundGray)
                        .frame(width: renderedSize.width, height: renderedSize.height)
                        .position(x: origin.x + renderedSize.width / 2, y: origin.y + renderedSize.height / 2)

                    ZStack {
                        if side == .front {
                            Image("BodyFront")
                                .resizable()
                                .scaledToFit()
                                .frame(width: imageRect.width, height: imageRect.height)
                                .position(x: imageRect.midX, y: imageRect.midY)
                        } else {
                            Image("BodyBack")
                                .resizable()
                                .scaledToFit()
                                .frame(width: imageRect.width, height: imageRect.height)
                                .position(x: imageRect.midX, y: imageRect.midY)
                        }

                        ForEach(markers.filter { $0.bodySide == side }, id: \.id) { marker in
                            ReadOnlyMarkerPin(
                                number: markerNumber(for: marker),
                                color: pinColor(for: marker)
                            )
                            .position(
                                x: imageRect.minX + CGFloat(marker.xPosition) * imageRect.width,
                                y: imageRect.minY + CGFloat(marker.yPosition) * imageRect.height
                            )
                        }
                    }
                    .frame(width: renderedSize.width, height: renderedSize.height)
                    .offset(x: origin.x, y: origin.y)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 430)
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

    private func bodyImageRect(in containerSize: CGSize) -> CGRect {
        let fitScale = min(
            containerSize.width / sourceBodyImageSize.width,
            containerSize.height / sourceBodyImageSize.height
        )
        let fittedSize = CGSize(
            width: sourceBodyImageSize.width * fitScale * bodyVisualScale,
            height: sourceBodyImageSize.height * fitScale * bodyVisualScale
        )
        return CGRect(
            x: (containerSize.width - fittedSize.width) / 2,
            y: (containerSize.height - fittedSize.height) / 2 - 6,
            width: fittedSize.width,
            height: fittedSize.height
        )
    }
}

private struct ReadOnlyMarkerPin: View {
    let number: String
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.85))
                .frame(width: 22, height: 22)
                .overlay(
                    Circle()
                        .stroke(.white, lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            Text(number)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
        }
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

