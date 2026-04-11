//
//  SplashView.swift
//  NurseryConnect
//
//  Purpose: Launch animation shown when the app becomes active.
//  Created by Thihansi Gunawardena on 2026-04-02.
//

import SwiftUI
import UIKit

struct SplashView: View {
    let onFinished: () -> Void

    @State private var logoScale: CGFloat = 0.0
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

            VStack(spacing: 12) {
                Group {
                    if let logo = appLogoImage {
                        Image(uiImage: logo)
                            .resizable()
                            .scaledToFit()
                    } else {
                        Image(systemName: "app.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Color.ncPrimary)
                            .padding(16)
                    }
                }
                .frame(width: 110, height: 110)
                .scaleEffect(logoScale)

                Text("NurseryConnect")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.ncTextPrimary.opacity(0.96))
                    .opacity(titleOpacity)
                    .offset(y: titleOffsetY)
            }
            .opacity(overallOpacity)
            .padding(.horizontal, 20)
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

        withAnimation(.spring(response: 0.55, dampingFraction: 0.72, blendDuration: 0.15)) {
            logoScale = 1.0
        }

        withAnimation(.easeOut(duration: 0.45).delay(0.24)) {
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

    /// Pulls the icon configured in Info.plist so splash matches the real app icon.
    private var appLogoImage: UIImage? {
        if let namedLogo = UIImage(named: "NurseryConnectLogo") {
            return namedLogo
        }

        guard
            let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
            let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
            let iconFiles = primary["CFBundleIconFiles"] as? [String],
            let iconName = iconFiles.last,
            let iconImage = UIImage(named: iconName)
        else {
            return nil
        }

        return iconImage
    }
}

#Preview {
    SplashView(onFinished: {})
}
