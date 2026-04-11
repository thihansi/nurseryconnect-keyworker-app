//
//  IncidentViewModel+Export.swift
//  NurseryConnect
//
//  Purpose: Generates text exports for incident reports.
//  Created by Thihansi Gunawardena on 2026-04-16.
//

import Foundation

// MARK: - IncidentViewModel + Export

extension IncidentViewModel {
    /// Builds a plain-text export suitable for email or notes apps.
    /// - Parameter report: Incident to summarise.
    /// - Returns: Multi-line description.
    func exportSummary(for report: IncidentReport) -> String {
        let categoryTitle = report.incidentCategory?.displayTitle ?? "Unknown"
        let statusTitle = report.incidentStatus?.displayTitle ?? "Unknown"
        let notified: String
        if let date = report.parentNotifiedAt {
            notified = date.ncFormattedDateTime()
        } else {
            notified = "Not recorded"
        }
        let witnessBlock = report.witnesses.isEmpty ? "None recorded" : report.witnesses.joined(separator: ", ")
        let markerBlock = report.markers.enumerated().map { index, marker in
            let side = marker.bodySide?.displayTitle ?? "Side"
            return "\(index + 1). \(side) @ (\(formatCoordinate(marker.xPosition)), \(formatCoordinate(marker.yPosition))) — \(marker.note)"
        }.joined(separator: "\n")
        let safeMarkerBlock = markerBlock.isEmpty ? "No markers recorded" : markerBlock
        return """
        Incident report
        Child: \(report.childName)
        Category: \(categoryTitle)
        Status: \(statusTitle)
        Reported: \(report.reportedAt.ncFormattedDateTime())
        Reporter: \(report.keyworkerName)
        Location: \(report.incidentLocation)

        Description:
        \(report.incidentDescription)

        Immediate action:
        \(report.immediateActionTaken)

        Witnesses: \(witnessBlock)

        Body markers:
        \(safeMarkerBlock)

        Parent notified at: \(notified)
        """
    }

    func generatePDF(for report: IncidentReport) -> Data {
        IncidentPDFGenerator.generate(report: report)
    }
}

private extension IncidentViewModel {
    private func formatCoordinate(_ value: Double) -> String {
        String(format: "%.2f", value)
    }
}

