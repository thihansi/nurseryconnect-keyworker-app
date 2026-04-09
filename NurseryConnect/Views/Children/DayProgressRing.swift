//
//  DayProgressRing.swift
//  NurseryConnect
//
//  Purpose: Compact circular progress indicator for daily task completion.
//

import SwiftUI

// MARK: - DayProgressRing

struct DayProgressRing: View {
    let completedCount: Int
    let totalCount: Int
    let progress: Double

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primaryTeal.opacity(0.2), lineWidth: 7)
            Circle()
                .trim(from: 0, to: max(0, min(animatedProgress, 1)))
                .stroke(
                    Color.primaryTeal,
                    style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(completedCount)/\(totalCount)")
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.primaryTeal)
                .monospacedDigit()
        }
        .frame(width: 56, height: 56)
        .onAppear {
            animatedProgress = progress
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                animatedProgress = newValue
            }
        }
        .accessibilityLabel("Day progress \(completedCount) of \(totalCount)")
    }
}

