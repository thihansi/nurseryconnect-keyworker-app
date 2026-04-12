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
    @Binding var selectedRootTab: Int
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @State private var bodyMapSide = BodySide.front
    @State private var showAcknowledgeConfirmation = false
    @State private var showPDFPreview = false
    @State private var showNotifications = false
    @State private var showRiddorInfo = false
    @State private var actionErrorMessage: String?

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
        .nurseryNavBar(
            notificationCount: notificationsViewModel.unreadCount,
            initials: keyworkerInitials,
            nurseryName: AppConstants.currentNurseryName,
            isRootScreen: false,
            onNotifications: { showNotifications = true },
            onProfile: { selectedRootTab = 2 }
        )
        .navigationDestination(isPresented: $showNotifications) {
            NotificationsView(selectedRootTab: $selectedRootTab)
        }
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
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer()
                        TimestampComplianceInfoButton()
                    }
                    HStack(alignment: .top, spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#A898FF").opacity(0.3), Color(hex: "#A898FF").opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 44, height: 44)
                            Circle()
                                .stroke(Color(hex: "#A898FF").opacity(0.48), lineWidth: 1)
                                .frame(width: 44, height: 44)
                            Image(systemName: "clock.fill")
                                .font(.system(size: 19, weight: .semibold))
                                .foregroundStyle(Color(hex: "#8E86FF"))
                        }
                        .accessibilityHidden(true)
                        Text(report.reportedAt.ncFormattedDateTime())
                            .font(.system(.title3, design: .rounded, weight: .semibold))
                            .foregroundStyle(Color.textPrimary)
                    }
                    .padding(Spacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.36), Color.white.opacity(0.18)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                            .fill(Color(hex: "#A898FF").opacity(0.42))
                            .frame(width: 4)
                            .padding(.vertical, 12)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                            .stroke(Color.white.opacity(0.72), lineWidth: 1)
                    }
                    .ncSoftShadow()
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
                            do {
                                try incidentViewModel.countersignReportOrThrow(report: report)
                                notificationsViewModel.addNotification(
                                    AppNotification(
                                        id: UUID(),
                                        type: .incidentApproved,
                                        title: "Incident approved",
                                        body: "Your incident report for \(report.childName) was approved by the manager.",
                                        timestamp: Date(),
                                        isRead: false,
                                        relatedEntityId: report.id.uuidString,
                                        relatedEntityType: .incident
                                    )
                                )
                            } catch {
                                actionErrorMessage = error.localizedDescription
                            }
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
                        Button {
                            notificationsViewModel.addNotification(
                                AppNotification(
                                    id: UUID(),
                                    type: .incidentRejected,
                                    title: "Incident needs revision",
                                    body: "Your incident report for \(report.childName) was returned for updates by the manager.",
                                    timestamp: Date(),
                                    isRead: false,
                                    relatedEntityId: report.id.uuidString,
                                    relatedEntityType: .incident
                                )
                            )
                        } label: {
                            Label("Simulate Manager Rejection", systemImage: "xmark.seal.fill")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundStyle(Color.alertRed)
                                .overlay(
                                    RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                                        .stroke(Color.alertRed, lineWidth: 1.5)
                                )
                        }
                    }
                    .padding()
                    .ncCardStyle()
                }
                if report.incidentStatus == .countersigned {
                    Button {
                        do {
                            try incidentViewModel.markParentNotifiedOrThrow(report: report)
                        } catch {
                            actionErrorMessage = error.localizedDescription
                        }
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
            .padding(.bottom, Spacing.md)
            .background(.ultraThinMaterial)
        }
        .alert("Could not update incident", isPresented: Binding(
            get: { actionErrorMessage != nil },
            set: { if !$0 { actionErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(actionErrorMessage ?? "Please try again.")
        }
        .confirmationDialog("Mark parent acknowledgement?", isPresented: $showAcknowledgeConfirmation, titleVisibility: .visible) {
            Button("Confirm acknowledgement") {
                do {
                    try incidentViewModel.acknowledgeReportOrThrow(report: report)
                } catch {
                    actionErrorMessage = error.localizedDescription
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Confirm that the parent / guardian has verbally or digitally acknowledged this incident report. This action is permanent and will be recorded with a timestamp.")
        }
        .fullScreenCover(isPresented: $showPDFPreview) {
            IncidentPDFPreviewView(
                report: report,
                selectedRootTab: $selectedRootTab,
                notificationCount: notificationsViewModel.unreadCount
            )
        }
    }

    private var keyworkerInitials: String {
        let parts = AppConstants.currentKeyworkerName.split(separator: " ").prefix(2)
        return parts.map { String($0.prefix(1)).uppercased() }.joined()
    }

    private func detailHeader(_ report: IncidentReport) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(report.childName)
                .font(.system(.title2, design: .default, weight: .bold))
                .foregroundStyle(Color.textPrimary)
            Text("\(report.keyworkerName) · \(report.reportedAt.ncFormattedDateTime())")
                .font(.system(.caption, design: .default, weight: .regular))
                .foregroundStyle(Color.textSecondary)
            if let status = report.incidentStatus {
                statusChip(for: status)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Color(.systemBackground))
        )
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        }
        .ncSoftShadow()
    }

    private func statusChip(for status: IncidentStatus) -> some View {
        HStack(spacing: 6) {
            Image(systemName: statusIcon(for: status))
                .font(.system(size: 12, weight: .bold))
            Text(status.displayTitle)
                .font(.system(.caption, design: .default, weight: .semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(statusColor(for: status), in: Capsule())
    }

    private func statusColor(for status: IncidentStatus) -> Color {
        if resolvedReport?.isParentNotificationOverdue == true {
            return .alertRed
        }
        switch status {
        case .submittedForReview:
            return .blue
        case .countersigned:
            return .blue
        case .parentNotified:
            return .blue
        case .acknowledged:
            return .successGreen
        }
    }

    private func statusIcon(for status: IncidentStatus) -> String {
        switch status {
        case .submittedForReview:
            return "paperplane.fill"
        case .countersigned:
            return "person.badge.checkmark"
        case .parentNotified:
            return "bell.fill"
        case .acknowledged:
            return "checkmark.seal.fill"
        }
    }

    private func infoGrid(_ report: IncidentReport) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.sm) {
            gridCell("Child", report.childName, icon: "person.fill", tint: Color(hex: "#A898FF"))
            gridCell("Category", report.incidentCategory?.displayTitle ?? "—", icon: "shield.lefthalf.filled", tint: Color(hex: "#8E86FF"))
            gridCell("Location", report.incidentLocation, icon: "mappin.and.ellipse", tint: Color(hex: "#6DD0FF"))
            gridCell("Reporter", report.keyworkerName, icon: "person.crop.circle.fill", tint: Color(hex: "#FF8AC6"))
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.34), Color.white.opacity(0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .stroke(Color.white.opacity(0.72), lineWidth: 1)
        }
        .ncSoftShadow()
    }

    private func gridCell(_ title: String, _ value: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title).ncLabelStyle(color: tint.opacity(0.85))
            }
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Radius.inner, style: .continuous)
                .fill(Color.white.opacity(0.28))
        )
        .overlay {
            RoundedRectangle(cornerRadius: Radius.inner, style: .continuous)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        }
        .shadow(color: tint.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

private struct Glassify: ViewModifier {
    func body(content: Content) -> some View {
        content.ncGlassCard()
    }
}

#Preview {
    NavigationStack {
        IncidentDetailView(reportId: UUID(), selectedRootTab: .constant(1))
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(NotificationsViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
