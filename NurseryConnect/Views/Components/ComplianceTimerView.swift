//
//  ComplianceTimerView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI
import Combine

struct ComplianceTimerView: View {
    let reportedAt: Date
    let parentNotifiedAt: Date?
    let acknowledgedAt: Date?
    var compact: Bool = false

    @State private var now = Date()
    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var notifyDeadline: Date { reportedAt.addingTimeInterval(2 * 60 * 60) }
    private var ackDeadline: Date { reportedAt.addingTimeInterval(4 * 60 * 60) }
    private var secondsRemaining: TimeInterval { notifyDeadline.timeIntervalSince(now) }
    private var elapsedHours: Double { max(now.timeIntervalSince(reportedAt) / 3600, 0) }

    var body: some View {
        Group {
            if compact {
                HStack(spacing: Spacing.xs) {
                    Circle().fill(statusColor).frame(width: 8, height: 8)
                    Text(compactText).font(.ncCaption).foregroundStyle(Color.textSecondary)
                }
            } else {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    HStack {
                        Label("Parent Notification Deadline", systemImage: "clock.fill")
                            .font(.ncSubheadline)
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        Text(formattedRemaining)
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundStyle(statusColor)
                    }
                    segmentedBar
                    HStack(spacing: Spacing.sm) {
                        Circle().fill(statusColor).frame(width: 8, height: 8)
                        Text(statusText)
                            .font(.ncCaption)
                            .foregroundStyle(statusColor)
                    }
                }
                .padding()
                .ncCardStyle()
                .accessibilityLabel("Parent notification compliance timer")
                .accessibilityValue(statusText)
                .opacity(isWarningState ? 0.86 : 1.0)
                .animation(isWarningState ? .easeInOut(duration: 1.0).repeatForever(autoreverses: true) : .default, value: isWarningState)
            }
        }
        .onReceive(timer) { now = $0 }
    }

    private var progress: Double {
        min(max(now.timeIntervalSince(reportedAt) / (2 * 60 * 60), 0), 1)
    }

    private var segmentedBar: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let unit = width / 4
            let markerX = min(max(elapsedHours / 4, 0), 1) * width
            ZStack(alignment: .leading) {
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: Radius.inner).fill(Color.primaryTeal.opacity(0.35)).frame(width: unit - 3)
                    RoundedRectangle(cornerRadius: Radius.inner).fill(Color.warningAmber.opacity(0.35)).frame(width: unit - 3)
                    RoundedRectangle(cornerRadius: Radius.inner).fill(Color.orange.opacity(0.35)).frame(width: unit - 3)
                    RoundedRectangle(cornerRadius: Radius.inner).fill(Color.alertRed.opacity(0.35)).frame(width: unit - 3)
                }
                Circle()
                    .fill(statusColor)
                    .frame(width: 14, height: 14)
                    .offset(x: markerX - 7)
            }
        }
        .frame(height: 16)
    }
    private var statusColor: Color {
        if parentNotifiedAt != nil && acknowledgedAt != nil { return .successGreen }
        if parentNotifiedAt == nil && now > notifyDeadline { return .alertRed }
        if acknowledgedAt == nil && now > ackDeadline { return .alertRed }
        if secondsRemaining < 30 * 60 { return .warningAmber }
        return .successGreen
    }
    private var statusText: String {
        if parentNotifiedAt != nil && acknowledgedAt != nil { return "All clear - parent notified and acknowledged." }
        if parentNotifiedAt == nil && now > notifyDeadline { return "OVERDUE - Notify parent immediately and inform Setting Manager." }
        if acknowledgedAt == nil && now > ackDeadline { return "CRITICAL - acknowledgement overdue. Escalate to manager." }
        return "\(formattedRemaining) remaining"
    }
    private var compactText: String { parentNotifiedAt == nil ? formattedRemaining : "Notified" }
    private var formattedRemaining: String {
        let mins = max(Int(secondsRemaining / 60), 0)
        return "\(mins / 60)h \(mins % 60)m"
    }

    private var isWarningState: Bool {
        statusColor == .warningAmber || statusColor == .alertRed
    }
}
