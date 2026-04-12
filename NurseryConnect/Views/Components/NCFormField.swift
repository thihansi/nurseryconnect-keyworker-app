//
//  NCFormField.swift
//  NurseryConnect
//
//  Purpose: Unified floating-label field system for incident wizard inputs.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

private struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 8
    var shakesPerUnit = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)), y: 0))
    }
}

private struct NCFieldContainer<Content: View>: View {
    let title: String
    let icon: String
    let isActive: Bool
    let hasError: Bool
    let errorText: String?
    let trailingHint: String?
    let content: Content

    @State private var shakeTrigger: CGFloat = 0

    init(
        title: String,
        icon: String,
        isActive: Bool,
        hasError: Bool,
        errorText: String? = nil,
        trailingHint: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.isActive = isActive
        self.hasError = hasError
        self.errorText = errorText
        self.trailingHint = trailingHint
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                    Image(systemName: icon)
                        .foregroundStyle(hasError ? Color.alertRed : Color.ncPrimaryPressed)
                    Text(title)
                        .font(.ncCaption)
                        .foregroundStyle(hasError ? Color.alertRed : (isActive ? Color.primaryTeal : Color.textPrimary))
                        .scaleEffect(isActive ? 0.9 : 1.0, anchor: .leading)
                        .offset(y: isActive ? -1 : 0)
                    Spacer()
                    if let trailingHint {
                        Text(trailingHint)
                            .font(.ncCaption)
                            .foregroundStyle(Color.textTertiary)
                    }
                }
                .padding(.top, Spacing.sm)
                content
                    .font(.ncBody)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.bottom, Spacing.sm)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, 6)
            .background(colorSchemeAdaptiveFieldFill)
            .overlay {
                RoundedRectangle(cornerRadius: Radius.field, style: .continuous)
                    .stroke(borderColor, lineWidth: 1.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: Radius.field, style: .continuous))
            .animation(.easeInOut(duration: 0.2), value: isActive)
            .modifier(ShakeEffect(animatableData: shakeTrigger))
            .onChange(of: hasError) { _, isNowError in
                if isNowError {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        shakeTrigger += 1
                    }
                }
            }

            if let errorText, hasError {
                Text(errorText)
                    .font(.ncCaption)
                    .foregroundStyle(Color.alertRed)
                    .transition(.opacity)
            }
        }
    }

    private var borderColor: Color {
        if hasError { return .alertRed }
        if isActive { return .primaryTeal }
        return Color.textSecondary.opacity(0.3)
    }

    private var colorSchemeAdaptiveFieldFill: Color {
        Color(uiColor: .secondarySystemBackground)
    }
}

struct NCTextFormField: View {
    let title: String
    let icon: String
    let placeholder: String
    @Binding var text: String
    var errorText: String?
    var accessibilityIdentifier: String?
    @FocusState private var isFocused: Bool

    var body: some View {
        NCFieldContainer(
            title: title,
            icon: icon,
            isActive: isFocused || !text.isEmpty,
            hasError: errorText != nil,
            errorText: errorText
        ) {
            TextField(placeholder, text: $text)
                .focused($isFocused)
                .textInputAutocapitalization(.sentences)
                .accessibilityIdentifier(accessibilityIdentifier ?? "")
        }
    }
}

struct NCTextEditorFormField: View {
    let title: String
    let icon: String
    let placeholder: String
    @Binding var text: String
    var limit: Int = 500
    var errorText: String?
    var accessibilityIdentifier: String?
    @FocusState private var isFocused: Bool

    var body: some View {
        NCFieldContainer(
            title: title,
            icon: icon,
            isActive: isFocused || !text.isEmpty,
            hasError: errorText != nil,
            errorText: errorText,
            trailingHint: "\(text.count) / \(limit)"
        ) {
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(.ncBody)
                        .foregroundStyle(Color.textTertiary)
                        .padding(.top, Spacing.xs)
                }
                TextEditor(text: $text)
                    .frame(minHeight: 120)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .focused($isFocused)
                    .accessibilityIdentifier(accessibilityIdentifier ?? "")
            }
        }
    }
}

struct NCPickerFormField: View {
    let title: String
    let icon: String
    let valueText: String
    var errorText: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            NCFieldContainer(
                title: title,
                icon: icon,
                isActive: !valueText.isEmpty,
                hasError: errorText != nil,
                errorText: errorText
            ) {
                HStack {
                    Text(valueText)
                        .foregroundStyle(valueText.isEmpty ? Color.textTertiary : Color.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.ncPrimaryPressed)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }
}
