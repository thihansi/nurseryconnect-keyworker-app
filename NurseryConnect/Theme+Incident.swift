//
//  Theme+Incident.swift
//  NurseryConnect
//
//  Purpose: Shared dark incident-reporting palette and status presentation helpers.
//  Created by Thihansi Gunawardena on 2026-04-16.
//

import SwiftUI

extension Color {
    static let incidentBackground = Color(hex: "#0F1117")
    static let incidentSurface = Color(hex: "#1A1D27")
    static let incidentSurfaceRaised = Color(hex: "#22263A")
    static let incidentAccent = Color(hex: "#4F8EF7")
    static let incidentWarning = Color(hex: "#F59E0B")
    static let incidentCritical = Color(hex: "#EF4444")
    static let incidentSuccess = Color(hex: "#10B981")
    static let incidentMuted = Color(hex: "#6B7280")
    static let incidentBorder = Color.white.opacity(0.08)
}

struct StatusStyle {
    let label: String
    let color: Color
    let icon: String

    static func `for`(_ status: IncidentStatus) -> StatusStyle {
        switch status {
        case .draft:
            return StatusStyle(label: "Draft", color: .incidentMuted, icon: "pencil.circle")
        case .submittedForReview:
            return StatusStyle(label: "Awaiting Review", color: .incidentWarning, icon: "clock.fill")
        case .countersigned:
            return StatusStyle(label: "Countersigned", color: .incidentAccent, icon: "checkmark.seal.fill")
        case .parentNotified:
            return StatusStyle(label: "Parent Notified", color: .incidentAccent, icon: "bell.fill")
        case .acknowledged:
            return StatusStyle(label: "Acknowledged", color: .incidentSuccess, icon: "checkmark.circle.fill")
        }
    }
}

extension View {
    func incidentCardStyle() -> some View {
        background(Color.incidentSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.incidentBorder, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 4)
    }
}

@ViewBuilder
func statusChip(_ label: String, color: Color) -> some View {
    Text(label.uppercased())
        .font(.caption2.weight(.semibold))
        .tracking(0.4)
        .lineLimit(1)
        .fixedSize(horizontal: true, vertical: false)
        .foregroundStyle(color)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(color.opacity(0.15))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
}
