//
//  NCButton.swift
//  NurseryConnect
//
//  Purpose: Unified button hierarchy for NurseryConnect interaction patterns.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

enum NCButtonVariant {
    case ncPrimary
    case ncSecondary
    case ncDestructive
    case ncGhost
    case ncIcon
}

struct NCButton: View {
    let title: String
    let icon: String?
    let variant: NCButtonVariant
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            label
        }
        .buttonStyle(NCButtonPressStyle(variant: variant, disabled: isDisabled))
        .disabled(isDisabled)
    }

    private var label: some View {
        Group {
            if variant == .ncIcon {
                Image(systemName: icon ?? "plus")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 44, height: 44)
            } else {
                HStack(spacing: Spacing.sm) {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    Text(title)
                        .font(variant == .ncGhost ? .ncCaption : .ncSubheadline)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .padding(.horizontal, Spacing.lg)
            }
        }
    }
}

private struct NCButtonPressStyle: ButtonStyle {
    let variant: NCButtonVariant
    let disabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed && !disabled
        configuration.label
            .foregroundStyle(foregroundColor)
            .background(backgroundView)
            .overlay(overlayView)
            .clipShape(RoundedRectangle(cornerRadius: variant == .ncIcon ? 22 : Radius.button, style: .continuous))
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .opacity(disabled ? 0.4 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isPressed)
            .shadow(color: (variant == .ncPrimary && !disabled) ? NCShadow.cardColor : .clear, radius: 12, x: 0, y: 4)
    }

    private var foregroundColor: Color {
        switch variant {
        case .ncPrimary:
            return .white
        case .ncSecondary:
            return .primaryTeal
        case .ncDestructive:
            return .alertRed
        case .ncGhost:
            return .textSecondary
        case .ncIcon:
            return .primaryTeal
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch variant {
        case .ncPrimary:
            LinearGradient(
                colors: [Color.primaryTeal, Color.primaryTeal.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .ncIcon:
            Color(.systemGray6)
        default:
            Color.clear
        }
    }

    @ViewBuilder
    private var overlayView: some View {
        switch variant {
        case .ncSecondary:
            RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
                .stroke(Color.primaryTeal, lineWidth: 1.5)
        case .ncDestructive:
            RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
                .stroke(Color.alertRed, lineWidth: 1.5)
        default:
            EmptyView()
        }
    }
}
