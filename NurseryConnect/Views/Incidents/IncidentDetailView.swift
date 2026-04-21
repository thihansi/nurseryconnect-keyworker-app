//
//  IncidentDetailView.swift
//  NurseryConnect
//
//  Purpose: Read-only incident review with notification simulation and export.
//  Created by Thihansi Gunawardena on 2026-04-01.
//

import SwiftData
import SwiftUI

// MARK: - IncidentDetailView

/// Presents a single incident with body map and workflow context.
struct IncidentDetailView: View {
    /// Identifier resolved against the shared incident view model.
    let reportId: UUID
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @State private var bodyMapSide = BodySide.front
    @State private var showAcknowledgeConfirmation = false
    @State private var showPDFPreview = false
    @State private var showRiddorInfo = false

    var body: some View {
        Group {
            if let report = resolvedReport {
                content(for: report)
            } else {
                Text("Incident not found.")
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .navigationTitle("Incident")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            incidentViewModel.refresh()
        }
    }

    /// Resolves the latest model instance from the view model cache.
    private var resolvedReport: IncidentReport? {
        incidentViewModel.incidents.first(where: { $0.id == reportId })
    }

    @ViewBuilder
    private func content(for report: IncidentReport) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                detailHeader(report)
                if report.incidentStatus == .draft {
                    NavigationLink {
                        NewIncidentReportView(resumeReport: report)
                    } label: {
                        NCButton(title: "Continue editing draft", icon: "pencil", variant: .ncSecondary) {}
                    }
                }
                if report.incidentStatus == .acknowledged {
                    Text("✓ Acknowledged")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.successGreen)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.successGreen.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                }
                if report.incidentStatus != .parentNotified && report.incidentStatus != .acknowledged {
                    ComplianceTimerView(
                        reportedAt: report.reportedAt,
                        parentNotifiedAt: report.parentNotifiedAt,
                        acknowledgedAt: report.acknowledgedAt
                    )
                }
                IncidentStatusTimelineView(
                    status: report.incidentStatus,
                    submittedAt: report.reportedAt,
                    countersignedAt: report.countersignedAt,
                    parentNotifiedAt: report.parentNotifiedAt,
                    acknowledgedAt: report.acknowledgedAt
                )
                if report.requiresOfstedEscalation {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Ofsted Notification May Be Required", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("This incident category may require formal Ofsted notification under RIDDOR 2013. The Setting Manager must review and submit the relevant RIDDOR form within 10 days. Use the PDF export to prepare documentation.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.95))
                        DisclosureGroup("Learn More", isExpanded: $showRiddorInfo) {
                            Text("• Notify Ofsted promptly for serious injuries or safeguarding concerns.\n• Maintain records in a secure and auditable format.\n• Retain incident records in line with statutory retention policy.")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.95))
                        }
                        .tint(.white)
                    }
                    .padding()
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                }
                infoGrid(report)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Reported")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer()
                        TimestampComplianceInfoButton()
                    }
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "clock.fill")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Color.primaryTeal)
                            .frame(width: LayoutConstants.minimumTapTarget, height: LayoutConstants.minimumTapTarget)
                            .accessibilityHidden(true)
                        Text(report.reportedAt.ncFormattedDateTime())
                            .font(.body)
                            .foregroundStyle(Color.textPrimary)
                    }
                    .padding(LayoutConstants.horizontalPadding)
                    .ncCardStyle()
                }
                InfoCardView(title: "Reporter", content: report.keyworkerName, icon: "person.crop.circle").modifier(Glassify())
                InfoCardView(title: "Description", content: report.incidentDescription, icon: "text.alignleft").modifier(Glassify())
                InfoCardView(title: "Immediate action", content: report.immediateActionTaken, icon: "cross.case.fill").modifier(Glassify())
                InfoCardView(
                    title: "Witnesses",
                    content: report.witnesses.isEmpty ? "None recorded" : report.witnesses.joined(separator: ", "),
                    icon: "person.3.fill"
                ).modifier(Glassify())
                IncidentBodyMapSectionView(markers: report.markers, side: $bodyMapSide)
                if report.incidentStatus == .submittedForReview {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Awaiting Manager Review")
                            .font(.headline.weight(.semibold))
                        Text("This report has been submitted for manager countersignature. It cannot be shared with the parent until a Room Leader or Setting Manager has reviewed and countersigned it.")
                            .font(.subheadline)
                            .foregroundStyle(Color.textSecondary)
                        Text("In production, this would be completed by the Setting Manager in their dashboard.")
                            .font(.caption.italic())
                            .foregroundStyle(Color.textSecondary)
                        Button {
                            _ = incidentViewModel.countersignReport(report: report)
                        } label: {
                            Label("Simulate Manager Countersignature", systemImage: "person.badge.checkmark")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundStyle(Color.primaryTeal)
                                .overlay(
                                    RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                                        .stroke(Color.primaryTeal, lineWidth: 1.5)
                                )
                        }
                    }
                    .padding()
                    .ncCardStyle()
                }
                if report.incidentStatus == .countersigned {
                    Button {
                        _ = incidentViewModel.markParentNotified(report: report)
                    } label: {
                        Text("Parent Notified")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.warningAmber)
                            .foregroundStyle(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                    }
                    .accessibilityLabel(Text("Simulate parent notification"))
                }
                if report.incidentStatus == .parentNotified {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Parent Acknowledgement")
                            .font(.headline.weight(.semibold))
                        Button {
                            showAcknowledgeConfirmation = true
                        } label: {
                            Label("Mark as Parent Acknowledged", systemImage: "checkmark.shield.fill")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.successGreen.opacity(0.2))
                                .foregroundStyle(Color.successGreen)
                                .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                        }
                        .accessibilityLabel("Mark as parent acknowledged")
                        .accessibilityHint("Confirms the parent has received and read this incident report")
                    }
                }
                Text("Data Retention: This record is classified as Special Category Data (UK GDPR Art. 9) and must be retained until the child's 21st birthday under the Limitation Act 1980. Do not delete without manager authorisation.")
                    .font(.caption.italic())
                    .foregroundStyle(Color.textSecondary)
                    .padding()
                    .ncCardStyle()
            }
            .padding(.horizontal, LayoutConstants.horizontalPadding)
            .padding(.vertical, LayoutConstants.verticalPadding)
        }
        .background(Color.softBackground)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Spacing.sm) {
                NCButton(title: "View Incident PDF", icon: "doc.text.magnifyingglass", variant: .ncPrimary) {
                    showPDFPreview = true
                }
                Text("🔒 This report is viewable in-app only. In a production system, external sharing would require encrypted transmission and a full audit log in accordance with UK GDPR Article 9.")
                    .font(.ncCaption)
                    .italic()
                    .foregroundStyle(Color.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.sm)
            .padding(.bottom, 96)
            .background(.ultraThinMaterial)
        }
        .confirmationDialog("Mark parent acknowledgement?", isPresented: $showAcknowledgeConfirmation, titleVisibility: .visible) {
            Button("Confirm acknowledgement") {
                _ = incidentViewModel.acknowledgeReport(report: report)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Confirm that the parent / guardian has verbally or digitally acknowledged this incident report. This action is permanent and will be recorded with a timestamp.")
        }
        .fullScreenCover(isPresented: $showPDFPreview) {
            IncidentPDFPreviewView(report: report)
        }
    }

    private func detailHeader(_ report: IncidentReport) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(report.childName)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color.textPrimary)
            Text("\(report.keyworkerName) · \(report.reportedAt.ncFormattedDateTime())")
                .font(.ncCaption)
                .foregroundStyle(Color.textSecondary)
            if let status = report.incidentStatus {
                HStack(spacing: Spacing.sm) {
                    Image(systemName: "checkmark.seal.fill")
                    Text(status.displayTitle)
                        .font(.ncSubheadline)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Spacing.md)
                .frame(height: 36)
                .background(StatusBadgeView(status: status))
                .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.lg)
        .ncGlassCard(radius: 0)
    }

    private func infoGrid(_ report: IncidentReport) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.sm) {
            gridCell("Child", report.childName)
            gridCell("Category", report.incidentCategory?.displayTitle ?? "—")
            gridCell("Location", report.incidentLocation)
            gridCell("Reporter", report.keyworkerName)
        }
        .padding(Spacing.md)
        .ncGlassCard()
    }

    private func gridCell(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).ncLabelStyle()
            Text(value)
                .font(.ncBody)
                .foregroundStyle(Color.textPrimary)
        }
        .padding(Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: Radius.inner).stroke(Color.textTertiary.opacity(0.15), lineWidth: 1)
        }
    }
}

private struct Glassify: ViewModifier {
    func body(content: Content) -> some View {
        content.ncGlassCard()
    }
}

#Preview {
    NavigationStack {
        IncidentDetailView(reportId: UUID())
    }
    .environmentObject(IncidentViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
