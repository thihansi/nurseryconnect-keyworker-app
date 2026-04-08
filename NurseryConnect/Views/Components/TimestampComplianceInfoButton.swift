//
//  TimestampComplianceInfoButton.swift
//  NurseryConnect
//
//  Purpose: Info affordance explaining automatic EYFS 2024 timestamp locking.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-24
//

import SwiftUI

// MARK: - TimestampComplianceInfoButton

/// Tappable info icon revealing statutory timestamp guidance (popover; sheet on compact width).
struct TimestampComplianceInfoButton: View {
    @State private var isPresentingInfo = false
    @ScaledMetric(relativeTo: .body) private var tapExtent: CGFloat = 44

    /// Statutory copy shown in the popover / sheet.
    private let message =
        "Timestamps are recorded automatically and cannot be modified to comply with EYFS 2024 statutory requirements."

    var body: some View {
        Button {
            isPresentingInfo = true
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 16))
                .foregroundStyle(Color.textTertiary)
                .frame(width: tapExtent, height: tapExtent)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Strings.A11y.timestampComplianceInfo)
        .popover(isPresented: $isPresentingInfo) {
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.leading)
                .padding()
                .frame(minWidth: 260)
                .presentationCompactAdaptation(.sheet)
        }
    }
}

// MARK: - Preview

#Preview("In context") {
    NavigationStack {
        HStack(spacing: 10) {
            Text("09:41")
                .font(.headline.weight(.bold))
                .monospacedDigit()
            TimestampComplianceInfoButton()
            Spacer()
        }
        .padding()
        .navigationTitle("Diary")
    }
    .background(Color.softBackground)
}
