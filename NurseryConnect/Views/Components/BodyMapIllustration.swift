//
//  BodyMapIllustration.swift
//  NurseryConnect
//
//  Purpose: Professional front/back anatomical illustration for incident body mapping.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

struct BodyMapIllustration: View {
    let side: BodySide

    var body: some View {
        ZStack {
            figure(side: .front)
                .opacity(side == .front ? 1 : 0)
                .rotation3DEffect(.degrees(side == .front ? 0 : 180), axis: (x: 0, y: 1, z: 0))

            figure(side: .back)
                .opacity(side == .back ? 1 : 0)
                .rotation3DEffect(.degrees(side == .front ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: side)
    }

    private func figure(side: BodySide) -> some View {
        VStack(spacing: 8) {
            Canvas { context, size in
                let sx = size.width / 200
                let sy = size.height / 380
                let figurePath = anatomicalPath(scaleX: sx, scaleY: sy)
                let lineColor = Color(uiColor: .systemGray2)

                context.fill(figurePath, with: .color(Color(.systemGray6).opacity(0.35)))
                context.stroke(
                    figurePath,
                    with: .color(lineColor),
                    style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)
                )

                if side == .back {
                    var spine = Path()
                    spine.move(to: CGPoint(x: 100 * sx, y: 84 * sy))
                    spine.addLine(to: CGPoint(x: 100 * sx, y: 228 * sy))
                    context.stroke(
                        spine,
                        with: .color(Color(uiColor: .systemGray4)),
                        style: StrokeStyle(lineWidth: 0.8, lineCap: .round, lineJoin: .round, dash: [3, 4])
                    )
                    context.stroke(shoulderBladeLeft(scaleX: sx, scaleY: sy), with: .color(Color(uiColor: .systemGray3)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round))
                    context.stroke(shoulderBladeRight(scaleX: sx, scaleY: sy), with: .color(Color(uiColor: .systemGray3)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round))
                } else {
                    context.fill(Path(ellipseIn: CGRect(x: 92 * sx, y: 30 * sy, width: 3 * sx, height: 3 * sy)), with: .color(Color(uiColor: .systemGray2)))
                    context.fill(Path(ellipseIn: CGRect(x: 105 * sx, y: 30 * sy, width: 3 * sx, height: 3 * sy)), with: .color(Color(uiColor: .systemGray2)))
                    var mouth = Path()
                    mouth.move(to: CGPoint(x: 95 * sx, y: 45 * sy))
                    mouth.addQuadCurve(to: CGPoint(x: 105 * sx, y: 45 * sy), control: CGPoint(x: 100 * sx, y: 48 * sy))
                    context.stroke(mouth, with: .color(Color(uiColor: .systemGray2)), style: StrokeStyle(lineWidth: 0.8, lineCap: .round))
                }
            }
            .frame(width: 200, height: 380)
            .aspectRatio(contentMode: .fit)

            Text(side == .front ? "Front" : "Back")
                .font(.system(.caption2, design: .rounded, weight: .medium))
                .foregroundStyle(Color(.systemGray))
        }
    }

    private func anatomicalPath(scaleX sx: CGFloat, scaleY sy: CGFloat) -> Path {
        var path = Path()

        path.addEllipse(in: CGRect(x: 77 * sx, y: 6 * sy, width: 46 * sx, height: 52 * sy))
        path.addArc(center: CGPoint(x: 77 * sx, y: 40 * sy), radius: 4 * sx, startAngle: .degrees(270), endAngle: .degrees(90), clockwise: true)
        path.addArc(center: CGPoint(x: 123 * sx, y: 40 * sy), radius: 4 * sx, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: true)

        path.move(to: CGPoint(x: 88 * sx, y: 58 * sy))
        path.addLine(to: CGPoint(x: 88 * sx, y: 84 * sy))
        path.move(to: CGPoint(x: 112 * sx, y: 58 * sy))
        path.addLine(to: CGPoint(x: 112 * sx, y: 84 * sy))

        path.move(to: CGPoint(x: 72 * sx, y: 84 * sy))
        path.addQuadCurve(to: CGPoint(x: 44 * sx, y: 96 * sy), control: CGPoint(x: 58 * sx, y: 90 * sy))
        path.move(to: CGPoint(x: 128 * sx, y: 84 * sy))
        path.addQuadCurve(to: CGPoint(x: 156 * sx, y: 96 * sy), control: CGPoint(x: 142 * sx, y: 90 * sy))

        path.move(to: CGPoint(x: 44 * sx, y: 96 * sy))
        path.addQuadCurve(to: CGPoint(x: 62 * sx, y: 200 * sy), control: CGPoint(x: 46 * sx, y: 150 * sy))
        path.addQuadCurve(to: CGPoint(x: 58 * sx, y: 228 * sy), control: CGPoint(x: 60 * sx, y: 214 * sy))

        path.move(to: CGPoint(x: 156 * sx, y: 96 * sy))
        path.addQuadCurve(to: CGPoint(x: 138 * sx, y: 200 * sy), control: CGPoint(x: 154 * sx, y: 150 * sy))
        path.addQuadCurve(to: CGPoint(x: 142 * sx, y: 228 * sy), control: CGPoint(x: 140 * sx, y: 214 * sy))

        path.move(to: CGPoint(x: 58 * sx, y: 228 * sy))
        path.addQuadCurve(to: CGPoint(x: 100 * sx, y: 238 * sy), control: CGPoint(x: 78 * sx, y: 236 * sy))
        path.addQuadCurve(to: CGPoint(x: 142 * sx, y: 228 * sy), control: CGPoint(x: 122 * sx, y: 236 * sy))

        drawArm(path: &path, isLeft: true, sx: sx, sy: sy)
        drawArm(path: &path, isLeft: false, sx: sx, sy: sy)
        drawLeg(path: &path, isLeft: true, sx: sx, sy: sy)
        drawLeg(path: &path, isLeft: false, sx: sx, sy: sy)

        return path
    }

    private func drawArm(path: inout Path, isLeft: Bool, sx: CGFloat, sy: CGFloat) {
        let dir: CGFloat = isLeft ? 1 : -1
        let shoulderX: CGFloat = isLeft ? 44 : 156
        let elbowX: CGFloat = isLeft ? 30 : 170
        let wristX: CGFloat = isLeft ? 34 : 166
        let innerOffset: CGFloat = isLeft ? 16 : -16

        path.move(to: CGPoint(x: shoulderX * sx, y: 96 * sy))
        path.addQuadCurve(to: CGPoint(x: elbowX * sx, y: 178 * sy), control: CGPoint(x: (shoulderX - (10 * dir)) * sx, y: 132 * sy))
        path.addQuadCurve(to: CGPoint(x: wristX * sx, y: 248 * sy), control: CGPoint(x: (elbowX + (2 * dir)) * sx, y: 214 * sy))
        path.addQuadCurve(to: CGPoint(x: (wristX + (9 * dir)) * sx, y: 272 * sy), control: CGPoint(x: (wristX + (11 * dir)) * sx, y: 258 * sy))
        path.addQuadCurve(to: CGPoint(x: (wristX + innerOffset) * sx, y: 248 * sy), control: CGPoint(x: (wristX + (7 * dir)) * sx, y: 274 * sy))
        path.addQuadCurve(to: CGPoint(x: (elbowX + innerOffset) * sx, y: 178 * sy), control: CGPoint(x: (elbowX + innerOffset) * sx, y: 214 * sy))
        path.addQuadCurve(to: CGPoint(x: (shoulderX + innerOffset) * sx, y: 96 * sy), control: CGPoint(x: (shoulderX + (8 * dir)) * sx, y: 134 * sy))
    }

    private func drawLeg(path: inout Path, isLeft: Bool, sx: CGFloat, sy: CGFloat) {
        if isLeft {
            path.move(to: CGPoint(x: 58 * sx, y: 228 * sy))
            path.addQuadCurve(to: CGPoint(x: 52 * sx, y: 322 * sy), control: CGPoint(x: 50 * sx, y: 276 * sy))
            path.addQuadCurve(to: CGPoint(x: 56 * sx, y: 372 * sy), control: CGPoint(x: 52 * sx, y: 350 * sy))
            path.addRoundedRect(in: CGRect(x: 46 * sx, y: 366 * sy, width: 26 * sx, height: 14 * sy), cornerSize: CGSize(width: 7 * sx, height: 7 * sy))

            path.move(to: CGPoint(x: 80 * sx, y: 238 * sy))
            path.addQuadCurve(to: CGPoint(x: 68 * sx, y: 320 * sy), control: CGPoint(x: 72 * sx, y: 280 * sy))
            path.addQuadCurve(to: CGPoint(x: 68 * sx, y: 372 * sy), control: CGPoint(x: 66 * sx, y: 350 * sy))
        } else {
            path.move(to: CGPoint(x: 142 * sx, y: 228 * sy))
            path.addQuadCurve(to: CGPoint(x: 148 * sx, y: 322 * sy), control: CGPoint(x: 150 * sx, y: 276 * sy))
            path.addQuadCurve(to: CGPoint(x: 144 * sx, y: 372 * sy), control: CGPoint(x: 148 * sx, y: 350 * sy))
            path.addRoundedRect(in: CGRect(x: 128 * sx, y: 366 * sy, width: 26 * sx, height: 14 * sy), cornerSize: CGSize(width: 7 * sx, height: 7 * sy))

            path.move(to: CGPoint(x: 120 * sx, y: 238 * sy))
            path.addQuadCurve(to: CGPoint(x: 132 * sx, y: 320 * sy), control: CGPoint(x: 128 * sx, y: 280 * sy))
            path.addQuadCurve(to: CGPoint(x: 132 * sx, y: 372 * sy), control: CGPoint(x: 134 * sx, y: 350 * sy))
        }
    }

    private func shoulderBladeLeft(scaleX sx: CGFloat, scaleY sy: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: 82 * sx, y: 104 * sy, width: 12 * sx, height: 32 * sy))
    }

    private func shoulderBladeRight(scaleX sx: CGFloat, scaleY sy: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: 106 * sx, y: 104 * sy, width: 12 * sx, height: 32 * sy))
    }
}
