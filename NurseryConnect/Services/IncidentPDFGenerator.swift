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
            let cg = ctx.cgContext
            draw(report: report, in: cg)
        }
    }

    private static func draw(report: IncidentReport, in context: CGContext) {
        let titleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 18), .foregroundColor: UIColor.white]
        let bodyAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.black]
        UIColor(red: 168 / 255, green: 152 / 255, blue: 1, alpha: 1).setFill()
        context.fill(CGRect(x: 20, y: 20, width: 555, height: 90))
        NSString(string: "Little Stars Nursery & Daycare").draw(in: CGRect(x: 32, y: 32, width: 520, height: 24), withAttributes: titleAttrs)
        NSString(string: "INCIDENT / ACCIDENT REPORT").draw(in: CGRect(x: 32, y: 56, width: 520, height: 22), withAttributes: titleAttrs)
        NSString(string: "RIDDOR-Aligned | EYFS Statutory Record").draw(in: CGRect(x: 32, y: 80, width: 520, height: 20), withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.white])

        let lines = [
            "Reference: \(report.id.uuidString.prefix(8))",
            "Status: \(report.incidentStatus?.displayTitle ?? "Unknown")",
            "Child: \(report.childName)",
            "Keyworker: \(report.keyworkerName)",
            "Date & Time: \(report.reportedAt.ncFormattedDateTime())",
            "Location: \(report.incidentLocation)",
            "Category: \(report.incidentCategory?.displayTitle ?? "Unknown")",
            "Description: \(report.incidentDescription)",
            "Immediate Action: \(report.immediateActionTaken)",
            "Witnesses: \(report.witnesses.isEmpty ? "None recorded" : report.witnesses.joined(separator: ", "))",
            "Parent Notified: \(report.parentNotifiedAt?.ncFormattedDateTime() ?? "Pending")",
            "Acknowledged: \(report.acknowledgedAt?.ncFormattedDateTime() ?? "Pending")",
            "Retention: Keep until the child's 21st birthday under Limitation Act 1980."
        ]
        var y: CGFloat = 130
        for line in lines {
            NSString(string: line).draw(in: CGRect(x: 30, y: y, width: 540, height: 36), withAttributes: bodyAttrs)
            y += 28
        }
    }
}
