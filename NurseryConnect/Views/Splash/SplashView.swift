//
//  SplashView.swift
//  NurseryConnect
//
//  Purpose: Launch animation shown when the app becomes active.
//  Created by Thihansi Gunawardena on 2026-04-02.
//

import SwiftUI

struct SplashView: View {
    let onFinished: () -> Void

    @State private var titleOpacity: Double = 0.0
    @State private var titleOffsetY: CGFloat = 10
    @State private var gradientStart: UnitPoint = .topLeading
    @State private var gradientEnd: UnitPoint = .bottomTrailing
    @State private var overallOpacity: Double = 1.0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.ncBackgroundBase, Color.ncBackgroundCanvas],
                startPoint: gradientStart,
                endPoint: gradientEnd
            )
            .ignoresSafeArea()

            HStack(spacing: 8) {
                Text("Nursery")
                    .foregroundStyle(Color(hex: "#7B6EF6"))
                Text("Connect")
                    .foregroundStyle(Color(hex: "#F04DA8"))
            }
            .font(.system(size: 48, weight: .bold, design: .rounded))
            .minimumScaleFactor(0.7)
            .lineLimit(1)
            .opacity(overallOpacity)
            .opacity(titleOpacity)
            .offset(y: titleOffsetY)
            .padding(.horizontal, 20)

            bottomStrip
                .opacity(overallOpacity)
        }
        .onAppear {
            playAnimation()
        }
    }

    private func playAnimation() {
        withAnimation(.easeInOut(duration: 2.0)) {
            gradientStart = .bottomLeading
            gradientEnd = .topTrailing
        }

        withAnimation(.easeOut(duration: 0.45).delay(0.20)) {
            titleOpacity = 1.0
            titleOffsetY = 0
        }

        withAnimation(.easeInOut(duration: 0.35).delay(2.0)) {
            overallOpacity = 0.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            onFinished()
        }
    }

    private var bottomStrip: some View {
        VStack {
            Spacer()
            GeometryReader { proxy in
                HStack(spacing: 0) {
                    Color(hex: "#F04DA8")
                        .frame(width: proxy.size.width * 0.18)
                    Color(hex: "#7B6EF6")
                }
            }
            .frame(height: 14)
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    SplashView(onFinished: {})
}
