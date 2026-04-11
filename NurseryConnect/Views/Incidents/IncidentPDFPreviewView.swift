//
//  IncidentPDFPreviewView.swift
//  NurseryConnect
//
//  Purpose: In-app secure PDF preview for incident records.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import PDFKit
import SwiftUI

struct IncidentPDFPreviewView: View {
    let report: IncidentReport
    @State private var pdfDocument: PDFDocument? = nil
    @State private var isLoading = true
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    VStack(spacing: 16) {
                        ProgressView()
                        Text("Preparing document…")
                            .font(.ncCaption)
                            .foregroundStyle(.textTertiary)
                    }
                } else if let doc = pdfDocument {
                    PDFKitView(document: doc)
                } else {
                    Text("Unable to generate PDF.")
                        .foregroundStyle(.textSecondary)
                }
            }
            .navigationTitle("Incident Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NCButton(title: "Done", icon: nil, variant: .ncGhost) { dismiss() }
                        .frame(width: 70)
                }
            }
        }
        .task {
            let data = IncidentPDFGenerator.generate(report: report)
            pdfDocument = PDFDocument(data: data)
            isLoading = false
        }
    }
}

struct PDFKitView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.document = document
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {}
}
