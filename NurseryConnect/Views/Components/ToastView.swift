//
//  ToastView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

enum ToastType {
    case success
    case error
    case warning

    var color: Color {
        switch self {
        case .success: return .successGreen
        case .error: return .alertRed
        case .warning: return .warningAmber
        }
    }

    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }
}

struct ToastView: View {
    let message: String
    let type: ToastType

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: type.icon)
                .foregroundStyle(.white)
            Text(message)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(type.color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

private struct ToastModifier: ViewModifier {
    @Binding var isPresenting: Bool
    let message: String
    let type: ToastType

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if isPresenting {
                    ToastView(message: message, type: type)
                        .padding(.horizontal, LayoutConstants.horizontalPadding)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                withAnimation(.easeInOut) {
                                    isPresenting = false
                                }
                            }
                        }
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isPresenting)
    }
}

extension View {
    func toast(isPresenting: Binding<Bool>, message: String, type: ToastType) -> some View {
        modifier(ToastModifier(isPresenting: isPresenting, message: message, type: type))
    }
}
