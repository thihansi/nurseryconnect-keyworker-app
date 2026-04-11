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
    /// Active silhouette side.
    @Binding var side: BodySide
    /// All markers; filtered visually by side.
    let markers: [BodyMapMarkerDraft]
    /// Delivers normalised tap coordinates for the active side.
    let onTapNormalized: (CGPoint) -> Void
    var isCriticalCategory = false
    @State private var ripplePoint: CGPoint?
    @State private var rippleProgress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Picker("Side", selection: $side) {
                ForEach(BodySide.allCases, id: \.self) { value in
                    Text(value.displayTitle).tag(value)
                }
            }
            .pickerStyle(.segmented)

            GeometryReader { proxy in
                ZStack {
                    BodyMapIllustration(side: side)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())

                    ForEach(markers.filter { $0.side == side }) { marker in
                        markerPin(isNewest: marker.id == markers.last?.id)
                            .position(
                                x: CGFloat(marker.xPosition) * proxy.size.width,
                                y: CGFloat(marker.yPosition) * proxy.size.height - 11
                            )
                            .accessibilityHidden(true)
                    }

                    if let ripplePoint {
                        Circle()
                            .stroke(pinColor.opacity(0.5), lineWidth: 2)
                            .frame(width: 16 + 48 * rippleProgress, height: 16 + 48 * rippleProgress)
                            .position(ripplePoint)
                            .opacity(1 - rippleProgress)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { value in
                            let point = value.location
                            guard proxy.size.width > 0, proxy.size.height > 0 else {
                                return
                            }
                            let normalized = CGPoint(
                                x: point.x / proxy.size.width,
                                y: point.y / proxy.size.height
                            )
                            onTapNormalized(normalized)
                            ripplePoint = point
                            rippleProgress = 0
                            withAnimation(.easeOut(duration: 0.35)) {
                                rippleProgress = 1
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                ripplePoint = nil
                            }
                        }
                )
            }
            .frame(height: 420)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Body map, \(side.displayTitle)"))
            .accessibilityHint(Text("Tap on the outline to place a marker."))
            Text(side.displayTitle)
                .font(.ncCaption)
                .foregroundStyle(Color.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private var pinColor: Color {
        isCriticalCategory ? .alertRed : .warningAmber
    }

    @ViewBuilder
    private func markerPin(isNewest: Bool) -> some View {
        ZStack {
            if isNewest {
                Circle()
                    .fill(pinColor.opacity(0.3))
                    .frame(width: 24, height: 24)
                    .scaleEffect(1.7)
                    .opacity(0)
                    .overlay(
                        Circle()
                            .fill(pinColor.opacity(0.3))
                            .frame(width: 24, height: 24)
                            .scaleEffect(1)
                            .opacity(0.3)
                            .animation(.easeOut(duration: 1.4).repeatForever(autoreverses: false), value: isNewest)
                    )
            }
            PinShape()
                .fill(pinColor.opacity(0.85))
                .frame(width: 14, height: 22)
                .overlay(alignment: .top) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 5, height: 5)
                        .offset(y: 5)
                }
                .shadow(color: pinColor.opacity(0.45), radius: 5, x: 0, y: 3)
        }
    }
}

private struct PinShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let circleHeight = rect.height * 0.64
        path.addEllipse(in: CGRect(x: rect.midX - 7, y: 0, width: 14, height: circleHeight))
        path.move(to: CGPoint(x: rect.midX - 4.5, y: circleHeight - 1))
        path.addLine(to: CGPoint(x: rect.midX + 4.5, y: circleHeight - 1))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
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
