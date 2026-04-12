//
//  IncidentSuccessOverlayView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

struct IncidentSuccessOverlayView: View {
    var body: some View {
        VStack {
            Spacer(minLength: 0)
            VStack(spacing: Spacing.xl) {
                SuccessCheckmarkAnimation()
                    .frame(width: 150, height: 150)
                Text("Incident Report Submitted")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                Text("Sent to manager for review. You will be notified once countersigned.")
                    .font(.ncBody)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: 460)
            .padding(.horizontal, Spacing.xl)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.softBackground.ignoresSafeArea())
    }
}

private struct SuccessCheckmarkAnimation: View {
    @State private var animate = false
    private let confettiColors: [Color] = [.primaryTeal, .warningAmber, .successGreen, .alertRed, .blue]

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                Circle()
                    .fill(Color.successGreen.opacity(0.2))
                    .frame(width: animate ? 120 : 20, height: animate ? 120 : 20)
                    .animation(.easeOut(duration: 0.6), value: animate)

                Canvas { context, size in
                    var path = Path()
                    path.move(to: CGPoint(x: size.width * 0.24, y: size.height * 0.54))
                    path.addLine(to: CGPoint(x: size.width * 0.43, y: size.height * 0.72))
                    path.addLine(to: CGPoint(x: size.width * 0.76, y: size.height * 0.33))
                    let trimmed = path.trimmedPath(from: 0, to: animate ? 1 : 0)
                    context.stroke(trimmed, with: .color(Color.successGreen), style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))

                    for index in 0..<20 {
                        let phase = (t + Double(index) * 0.06).truncatingRemainder(dividingBy: 1.0)
                        let angle = Double(index) / 20 * .pi * 2
                        let radius = phase * 70
                        let x = size.width / 2 + cos(angle) * radius
                        let y = size.height / 2 - sin(angle) * radius + phase * 28
                        let rect = CGRect(x: x, y: y, width: 6, height: 6)
                        context.opacity = max(1 - phase, 0)
                        context.fill(Path(ellipseIn: rect), with: .color(confettiColors[index % confettiColors.count]))
                    }
                }
            }
        }
        .onAppear { animate = true }
    }
}
