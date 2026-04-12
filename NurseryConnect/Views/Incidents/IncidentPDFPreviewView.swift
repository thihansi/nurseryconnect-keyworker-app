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
    @Binding var selectedRootTab: Int
    let notificationCount: Int
    @State private var showNotifications = false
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
            .nurseryNavBar(
                notificationCount: notificationCount,
                initials: keyworkerInitials,
                nurseryName: AppConstants.currentNurseryName,
                isRootScreen: false,
                onNotifications: { showNotifications = true },
                onProfile: { selectedRootTab = 2 }
            )
            .navigationDestination(isPresented: $showNotifications) {
                NotificationsView(selectedRootTab: $selectedRootTab)
            }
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

    private var keyworkerInitials: String {
        let parts = AppConstants.currentKeyworkerName.split(separator: " ").prefix(2)
        return parts.map { String($0.prefix(1)).uppercased() }.joined()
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
