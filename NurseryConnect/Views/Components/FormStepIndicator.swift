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
    @State private var shimmerOffset: CGFloat = -140

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Text("Step \(displayIndex) of \(totalSteps)")
                    .font(.ncCaption)
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                Text(activeStepTitle)
                    .font(.ncCaption)
                    .foregroundStyle(Color.textSecondary)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                    Capsule()
                        .fill(Color.primaryTeal.opacity(0.6))
                        .frame(width: proxy.size.width * completedProgress)
                    Capsule()
                        .fill(Color.primaryTeal)
                        .frame(width: proxy.size.width * progress)
                        .overlay(alignment: .leading) {
                            LinearGradient(
                                colors: [.clear, .white.opacity(0.45), .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: 100)
                            .offset(x: shimmerOffset)
                            .mask(Capsule())
                        }
                }
            }
            .frame(height: 6)
            .padding(.horizontal, Spacing.md)
        }
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                shimmerOffset = 260
            }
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

    private var completedProgress: CGFloat {
        guard totalSteps > 0 else { return 0 }
        let completed = max(displayIndex - 1, 0)
        return CGFloat(completed) / CGFloat(totalSteps)
    }

    private var activeStepTitle: String {
        let titles: [String]
        if totalSteps == 3 {
            titles = ["Basics & Details", "Body Map", "Review"]
        } else {
            titles = ["Basics", "Incident Details", "Body Map", "Review"]
        }
        let index = min(max(displayIndex - 1, 0), titles.count - 1)
        return titles[index]
    }
}

#Preview {
    FormStepIndicator(currentStep: 1, totalSteps: 4)
}
