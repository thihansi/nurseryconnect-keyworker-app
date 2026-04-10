//
//  DiaryFieldChrome.swift
//  NurseryConnect
//
//  Purpose: Shared labels, field chrome, and inline validation for diary add-entry forms.
//  Light Liquid Glass aesthetic — matches app design token system.
//  Created by Thihansi Gunawardena on 2026-04-10.
//

import SwiftUI

// MARK: - DiaryFieldChrome

enum DiaryFieldChrome {

    // MARK: Required label
    /// Label + asterisk for required fields. Ink-on-light.
    static func requiredLabel(_ title: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#252A5A"))   // typography.on_glass_light.primary
            Text("*")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color(hex: "#FF8880"))   // modules.incidents.accent
                .accessibilityLabel("required")
        }
    }

    // MARK: Optional caption
    static func optionalCaption() -> some View {
        Text("Optional")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color(hex: "#9BA3C8"))       // neutral.400
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color(hex: "#9BA3C8").opacity(0.10), in: Capsule())
            .overlay(Capsule().stroke(Color(hex: "#C8CCE8"), lineWidth: 0.5))
    }

    // MARK: Inline error
    /// Field-level validation message — coral pill.
    struct InlineError: View {
        let message: String?
        let show: Bool

        var body: some View {
            if show, let message {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption.weight(.semibold))
                    Text(message)
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(Color(hex: "#FF8880"))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(hex: "#FF8880").opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color(hex: "#FF8880").opacity(0.30), lineWidth: 1)
                )
                .transition(.scale(scale: 0.94).combined(with: .opacity))
            }
        }
    }
}

// MARK: - diaryLightField modifier

extension View {
    /// Frosted white input field — consistent with app glass card style.
    func diaryLightField(minHeight: CGFloat = 44) -> some View {
        self
            .foregroundStyle(Color(hex: "#252A5A"))
            .tint(Color(hex: "#A898FF"))
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(minHeight: minHeight, alignment: .topLeading)
            .background(Color.white.opacity(0.70), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.06), radius: 4, x: 0, y: 2)
    }
}

// MARK: - EYFSAreaChipRow

/// Horizontal EYFS area selector — light capsule chips with module accent glows.
struct EYFSAreaChipRow: View {
    let title: String
    @Binding var selection: EYFSArea?
    let validationMessage: String?
    let showValidation: Bool

    init(
        title: String = "EYFS Area",
        selection: Binding<EYFSArea?>,
        validationMessage: String?,
        showValidation: Bool
    ) {
        self.title = title
        self._selection = selection
        self.validationMessage = validationMessage
        self.showValidation = showValidation
    }

    /// Design-token accent for each EYFS slot.
    private func accent(for area: EYFSArea) -> Color {
        switch area {
        case .communicationLanguage:    return Color(hex: "#6DD0FF")   // sky
        case .physicalDevelopment:      return Color(hex: "#5EFFC0")   // mint
        case .personalSocialEmotional:  return Color(hex: "#FF8AC6")   // blossom
        case .literacy:                 return Color(hex: "#FFD740")   // butter
        case .mathematics:              return Color(hex: "#A898FF")   // lavender
        case .understandingWorld:       return Color(hex: "#FFA06E")   // peach
        case .expressiveArtsDesign:     return Color(hex: "#FF8880")   // coral
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            DiaryFieldChrome.requiredLabel(title)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(EYFSArea.allCases, id: \.self) { area in
                        let isSelected = selection == area
                        let ac = accent(for: area)

                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                                selection = area
                            }
                        } label: {
                            Text(area.displayTitle)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(isSelected ? Color(hex: "#252A5A") : Color(hex: "#6B74A8"))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background {
                                    if isSelected {
                                        Capsule()
                                            .fill(ac.opacity(0.18))
                                            .overlay(Capsule().stroke(ac.opacity(0.55), lineWidth: 1.5))
                                    } else {
                                        Capsule()
                                            .fill(.ultraThinMaterial)
                                            .overlay(Capsule().fill(Color.white.opacity(0.65)))
                                            .overlay(Capsule().stroke(Color(hex: "#C8CCE8"), lineWidth: 1))
                                    }
                                }
                                .shadow(
                                    color: isSelected ? ac.opacity(0.22) : Color(hex: "#A898FF").opacity(0.08),
                                    radius: isSelected ? 8 : 3, x: 0, y: isSelected ? 4 : 1
                                )
                        }
                        .buttonStyle(.plain)
                        .scaleEffect(isSelected ? 1.04 : 1.0)
                        .animation(.spring(response: 0.28, dampingFraction: 0.65), value: isSelected)
                    }
                }
                .padding(.vertical, 4)
            }

            DiaryFieldChrome.InlineError(
                message: validationMessage,
                show: showValidation && validationMessage != nil
            )
        }
    }
}
