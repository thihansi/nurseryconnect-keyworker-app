//
//  TimestampComplianceInfoButton.swift
//  NurseryConnect
//
//  Purpose: Info affordance explaining automatic EYFS timestamp locking.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-24
//

import SwiftUI

// MARK: - TimestampComplianceInfoButton

/// Tappable info icon revealing statutory timestamp guidance.
struct TimestampComplianceInfoButton: View {
    @State private var isPresentingInfo = false
    /// Optional override for the compliance help copy.
    var message: String = "Timestamp is automatically recorded and cannot be modified to comply with EYFS statutory requirements."

    var body: some View {
        Button {
            isPresentingInfo = true
        } label: {
            Image(systemName: "info.circle")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.primaryTeal)
                .frame(width: LayoutConstants.minimumTapTarget, height: LayoutConstants.minimumTapTarget)
        }
        .accessibilityLabel(Text("Timestamp compliance information"))
        .popover(isPresented: $isPresentingInfo) {
            Text(message)
            .font(.footnote)
            .padding()
            .frame(minWidth: 260)
        }
    }
}

#Preview {
    TimestampComplianceInfoButton()
}
