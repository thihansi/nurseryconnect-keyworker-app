//
//  ButtonStyles.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

struct NCPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color.ncPrimary.opacity(configuration.isPressed ? 0.85 : 1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct NCSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.ncPrimary.opacity(configuration.isPressed ? 0.75 : 1))
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color.clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.ncPrimary.opacity(configuration.isPressed ? 0.75 : 1), lineWidth: 1.5)
            )
    }
}

struct NCDestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.ncAlert.opacity(configuration.isPressed ? 0.75 : 1))
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color.clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.ncAlert.opacity(configuration.isPressed ? 0.75 : 1), lineWidth: 1.5)
            )
    }
}

struct NCGhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.ncPrimary.opacity(configuration.isPressed ? 0.75 : 1))
            .padding(.vertical, 8)
            .frame(minHeight: 44)
    }
}

struct NCChipButtonStyle: ButtonStyle {
    var isSelected: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ncCaption.weight(.semibold))
            .foregroundStyle((isSelected ? Color.white : Color.ncPrimary).opacity(configuration.isPressed ? 0.8 : 1))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minHeight: 36)
            .background(
                (isSelected ? Color.ncPrimary : Color.clear),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.ncPrimary.opacity(0.45), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.26, dampingFraction: 0.78), value: configuration.isPressed)
    }
}
