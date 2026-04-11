//
//  IncidentPDFGenerator.swift
//  NurseryConnect
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import Foundation
import UIKit

enum IncidentPDFGenerator {
    static func generate(report: IncidentReport) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842), format: format)
        return renderer.pdfData { ctx in
            ctx.beginPage()
            draw(report: report, rendererContext: ctx)
        }
    }

    private static func draw(report: IncidentReport, rendererContext: UIGraphicsPDFRendererContext) {
        let pageBounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let contentX: CGFloat = 28
        let contentWidth: CGFloat = pageBounds.width - 56
        var cursorY: CGFloat = 22

        let headerBg = UIColor(red: 168 / 255, green: 152 / 255, blue: 1, alpha: 1)
        let titleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 18), .foregroundColor: UIColor.white]
        let subtitleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.white]
        let headingAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 13), .foregroundColor: UIColor.black]
        let bodyAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.black]

        func ensureSpace(_ required: CGFloat) {
            if cursorY + required > pageBounds.height - 30 {
                rendererContext.beginPage()
                cursorY = 22
            }
        }

        func drawWrapped(_ text: String, attrs: [NSAttributedString.Key: Any], topInset: CGFloat = 8, bottomInset: CGFloat = 10) {
            let drawingRect = CGRect(x: contentX + 12, y: cursorY + topInset, width: contentWidth - 24, height: 1000)
            let measured = NSString(string: text).boundingRect(
                with: CGSize(width: drawingRect.width, height: 1000),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attrs,
                context: nil
            )
            let blockHeight = max(46, measured.height + topInset + bottomInset)
            ensureSpace(blockHeight + 8)
            UIColor(white: 0.96, alpha: 1).setFill()
            UIBezierPath(roundedRect: CGRect(x: contentX, y: cursorY, width: contentWidth, height: blockHeight), cornerRadius: 10).fill()
            NSString(string: text).draw(
                with: CGRect(x: contentX + 12, y: cursorY + topInset, width: contentWidth - 24, height: blockHeight - 16),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attrs,
                context: nil
            )
            cursorY += blockHeight + 8
        }

        ensureSpace(110)
        headerBg.setFill()
        UIBezierPath(roundedRect: CGRect(x: contentX, y: cursorY, width: contentWidth, height: 94), cornerRadius: 12).fill()
        NSString(string: "Little Stars Nursery & Daycare").draw(in: CGRect(x: contentX + 14, y: cursorY + 12, width: contentWidth - 20, height: 24), withAttributes: titleAttrs)
        NSString(string: "INCIDENT / ACCIDENT REPORT").draw(in: CGRect(x: contentX + 14, y: cursorY + 37, width: contentWidth - 20, height: 24), withAttributes: titleAttrs)
        NSString(string: "RIDDOR-Aligned | EYFS Statutory Record | Confidential Child Safeguarding Record").draw(in: CGRect(x: contentX + 14, y: cursorY + 66, width: contentWidth - 20, height: 20), withAttributes: subtitleAttrs)
        cursorY += 104

        drawWrapped("Reference: \(report.id.uuidString.prefix(8))   Status: \(report.incidentStatus?.displayTitle ?? "Unknown")", attrs: headingAttrs)

        drawWrapped("""
        Child Name: \(report.childName)
        Keyworker: \(report.keyworkerName)
        Date & Time: \(report.reportedAt.ncFormattedDateTime())
        Location: \(report.incidentLocation)
        Category: \(report.incidentCategory?.displayTitle ?? "Unknown")
        """, attrs: bodyAttrs)

        drawWrapped("DESCRIPTION OF INCIDENT\n\(report.incidentDescription)", attrs: bodyAttrs)
        drawWrapped("IMMEDIATE ACTION TAKEN\n\(report.immediateActionTaken)", attrs: bodyAttrs)
        drawWrapped("WITNESSES\n\(report.witnesses.isEmpty ? "None recorded" : report.witnesses.joined(separator: ", "))", attrs: bodyAttrs)

        let frontMarkers = report.markers.filter { $0.bodySide == .front }.map(\.note).joined(separator: "; ")
        let backMarkers = report.markers.filter { $0.bodySide == .back }.map(\.note).joined(separator: "; ")
        drawWrapped("BODY MAP MARKERS\nFront: \(frontMarkers.isEmpty ? "None" : frontMarkers)\nBack: \(backMarkers.isEmpty ? "None" : backMarkers)", attrs: bodyAttrs)

        drawWrapped("PARENT NOTIFICATION\nNotified at: \(report.parentNotifiedAt?.ncFormattedDateTime() ?? "Pending")\nAcknowledged at: \(report.acknowledgedAt?.ncFormattedDateTime() ?? "Pending")", attrs: bodyAttrs)

        drawWrapped("LEGAL COMPLIANCE NOTICE\nThis record must be retained until the child's 21st birthday (Limitation Act 1980). This report is classified as Special Category Data under UK GDPR Article 9.", attrs: bodyAttrs)

        drawWrapped("Keyworker Signature: ____________________    Date: __________\nManager Signature: _____________________    Date: __________", attrs: bodyAttrs)

        // Footer stamp for auditing.
        ensureSpace(20)
        NSString(string: "Generated: \(Date().ncFormattedDateTime())").draw(in: CGRect(x: contentX, y: cursorY, width: contentWidth, height: 18), withAttributes: [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.darkGray])
        cursorY += 18

        // Keep compiler from warning about mutable cursor not reused in future edits.
        _ = cursorY
    }
}
