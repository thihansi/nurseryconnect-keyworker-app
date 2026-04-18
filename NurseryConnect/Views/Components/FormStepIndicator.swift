//
//  FormStepIndicator.swift
//  NurseryConnect
//
//  Purpose: Shows progress through a multi-step incident wizard.
//  Created by Thihansi Gunawardena on 2026-03-25.
//

import SwiftUI

// MARK: - FormStepIndicator

/// Textual step counter for guided forms.
struct FormStepIndicator: View {
    /// Zero-based current step.
    let currentStep: Int
    /// Total steps in the flow.
    let totalSteps: Int
    let stepTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Step \(displayIndex) of \(totalSteps) · \(stepTitle)")
                .font(.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundStyle(Color.ncTextSecondary)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.ncBorder)
                    Capsule()
                        .fill(Color.ncPrimary)
                        .frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 4)
        }
        .accessibilityLabel(Text("Step \(displayIndex) of \(totalSteps)"))
    }

    private var displayIndex: Int {
        min(max(currentStep + 1, 1), totalSteps)
    }

    private var progress: CGFloat {
        guard totalSteps > 0 else { return 0 }
        return CGFloat(displayIndex) / CGFloat(totalSteps)
    }

}

#Preview {
    FormStepIndicator(currentStep: 1, totalSteps: 3, stepTitle: "Body Map")
}
