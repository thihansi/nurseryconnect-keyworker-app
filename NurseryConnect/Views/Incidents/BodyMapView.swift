//
//  BodyMapView.swift
//  NurseryConnect
//
//  Purpose: Tap-to-mark front/back silhouettes for incident documentation.
//  Created by Thihansi Gunawardena on 2026-03-25.
//

import SwiftUI

// MARK: - BodyMapView

/// Interactive silhouette with normalised marker coordinates.
struct BodyMapView: View {
    private let diagramSize = CGSize(width: 375, height: 600)
    private let sourceBodyImageSize = CGSize(width: 451, height: 1024)
    private let bodyVisualScale: CGFloat = 0.78
    private let accentPurple = Color.ncPrimary
    private let markerRed = Color.ncDanger
    private let backgroundGray = Color.ncSurface

    /// Active silhouette side.
    @Binding var side: BodySide
    /// All markers; filtered visually by side.
    let markers: [BodyMapMarkerDraft]
    /// Delivers normalised tap coordinates for the active side.
    let onTapNormalized: (CGPoint) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: 8) {
                ForEach(BodySide.allCases, id: \.self) { value in
                    Button {
                        side = value
                    } label: {
                        Text(value.displayTitle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(side == value ? Color.white : Color.ncTextSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(side == value ? accentPurple : Color.ncSurface)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.ncBorder, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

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
                            FrontBodyView()
                                .frame(width: imageRect.width, height: imageRect.height)
                                .position(x: imageRect.midX, y: imageRect.midY)
                        } else {
                            BackBodyView()
                                .frame(width: imageRect.width, height: imageRect.height)
                                .position(x: imageRect.midX, y: imageRect.midY)
                        }

                        ForEach(markersForCurrentSide) { marker in
                            markerPin(marker)
                                .position(
                                    x: imageRect.minX + CGFloat(marker.xPosition) * imageRect.width,
                                    y: imageRect.minY + CGFloat(marker.yPosition) * imageRect.height
                                )
                                .accessibilityHidden(true)
                                .transition(.scale(scale: 0.1).combined(with: .opacity))
                        }
                    }
                    .frame(width: renderedSize.width, height: renderedSize.height)
                    .offset(x: origin.x, y: origin.y)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.ncPrimary.opacity(0.3), lineWidth: 1)
                    )
                }
                .overlay(alignment: .top) {
                    Text("\(markersForCurrentSide.count) markers")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.ncPrimary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.ncSurface, in: Capsule())
                        .overlay(Capsule().stroke(Color.ncPrimary.opacity(0.35), lineWidth: 1))
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .gesture(
                    SpatialTapGesture()
                        .onEnded { value in
                            guard proxy.size.width > 0, proxy.size.height > 0 else {
                                return
                            }

                            let localPoint = CGPoint(
                                x: value.location.x - origin.x,
                                y: value.location.y - origin.y
                            )
                            guard imageRect.contains(localPoint) else { return }

                            let normalized = CGPoint(
                                x: (localPoint.x - imageRect.minX) / imageRect.width,
                                y: (localPoint.y - imageRect.minY) / imageRect.height
                            )
                            guard normalized.x >= 0, normalized.x <= 1,
                                  normalized.y >= 0, normalized.y <= 1 else { return }
                            guard BodyHitRegion.contains(normalizedPoint: normalized, side: side) else { return }
                            onTapNormalized(normalized)
                        }
                )
            }
            .frame(height: 430)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Body map, \(side.displayTitle)"))
            .accessibilityHint(Text("Tap on the outline to place a marker."))
            Text("Tap on the body to mark injury location")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 24)
    }

    private var markersForCurrentSide: [BodyMapMarkerDraft] {
        markers.filter { $0.side == side }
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

    private func markerPin(_ marker: BodyMapMarkerDraft) -> some View {
        Text("\(marker.displayIndex)")
            .font(.caption.bold())
            .foregroundStyle(markerRed)
            .frame(width: 26, height: 26)
            .background(Color.white, in: Circle())
            .overlay(Circle().stroke(markerRed, lineWidth: 2))
            .shadow(color: Color.black.opacity(0.12), radius: 2, x: 0, y: 1)
    }
}

private struct FrontBodyView: View {
    var body: some View {
        Image("BodyFront")
            .resizable()
            .scaledToFit()
    }
}

private struct BackBodyView: View {
    var body: some View {
        Image("BodyBack")
            .resizable()
            .scaledToFit()
    }
}

private enum BodyHitRegion {
    static func contains(normalizedPoint point: CGPoint, side: BodySide) -> Bool {
        silhouettePath(for: side).contains(point)
    }

    private static func silhouettePath(for side: BodySide) -> Path {
        var path = Path()

        // Head + neck
        path.addEllipse(in: CGRect(x: 0.40, y: 0.02, width: 0.20, height: 0.18))
        path.addRoundedRect(in: CGRect(x: 0.455, y: 0.175, width: 0.09, height: 0.05), cornerSize: CGSize(width: 0.03, height: 0.03))

        // Torso
        path.addRoundedRect(in: CGRect(x: 0.30, y: 0.20, width: 0.40, height: 0.46), cornerSize: CGSize(width: 0.16, height: 0.08))

        // Arms + forearms + hands
        path.addRoundedRect(in: CGRect(x: 0.18, y: 0.27, width: 0.14, height: 0.38), cornerSize: CGSize(width: 0.08, height: 0.08))
        path.addRoundedRect(in: CGRect(x: 0.68, y: 0.27, width: 0.14, height: 0.38), cornerSize: CGSize(width: 0.08, height: 0.08))
        path.addEllipse(in: CGRect(x: 0.15, y: 0.60, width: 0.12, height: 0.10))
        path.addEllipse(in: CGRect(x: 0.73, y: 0.60, width: 0.12, height: 0.10))

        // Hips + legs + feet
        path.addRoundedRect(in: CGRect(x: 0.35, y: 0.60, width: 0.30, height: 0.12), cornerSize: CGSize(width: 0.10, height: 0.06))
        path.addRoundedRect(in: CGRect(x: 0.36, y: 0.67, width: 0.12, height: 0.28), cornerSize: CGSize(width: 0.06, height: 0.06))
        path.addRoundedRect(in: CGRect(x: 0.52, y: 0.67, width: 0.12, height: 0.28), cornerSize: CGSize(width: 0.06, height: 0.06))
        // Extend hit area for lower-leg/ankle and foot taps.
        path.addRoundedRect(in: CGRect(x: 0.35, y: 0.90, width: 0.14, height: 0.08), cornerSize: CGSize(width: 0.05, height: 0.04))
        path.addRoundedRect(in: CGRect(x: 0.51, y: 0.90, width: 0.14, height: 0.08), cornerSize: CGSize(width: 0.05, height: 0.04))
        path.addRoundedRect(in: CGRect(x: 0.31, y: 0.95, width: 0.20, height: 0.05), cornerSize: CGSize(width: 0.05, height: 0.03))
        path.addRoundedRect(in: CGRect(x: 0.49, y: 0.95, width: 0.20, height: 0.05), cornerSize: CGSize(width: 0.05, height: 0.03))

        return path
    }
}

#Preview {
    struct PreviewHolder: View {
        @State private var side = BodySide.front
        @State private var markers: [BodyMapMarkerDraft] = []

        var body: some View {
            BodyMapView(side: $side, markers: markers) { point in
                let draft = BodyMapMarkerDraft(
                    id: UUID(),
                    xPosition: Double(point.x),
                    yPosition: Double(point.y),
                    side: side,
                    note: "",
                    displayIndex: markers.count + 1
                )
                markers.append(draft)
            }
            .padding()
        }
    }
    return PreviewHolder()
}
