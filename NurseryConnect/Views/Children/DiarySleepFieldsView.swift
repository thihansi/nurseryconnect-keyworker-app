//
//  DiarySleepFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for sleep diary entry creation.
//  Light Liquid Glass aesthetic.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiarySleepFieldsView

/// Field group for sleep diary entries.
struct DiarySleepFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    // modules.sleep.accent.light — sky #6DD0FF
    private let accent = Color(hex: "#6DD0FF")

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Hint banner
            HStack(spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .foregroundStyle(accent)
                    .font(.caption.weight(.semibold))
                Text("Record the sleep window for this session.")
                    .font(.caption)
                    .foregroundStyle(Color(hex: "#6B74A8"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(accent.opacity(0.28), lineWidth: 1)
            )

            // From / To cells
            HStack(spacing: 14) {
                sleepTimeCell(label: "From", binding: bindingSleepStart, errorKey: "sleepStart")
                sleepTimeCell(label: "To",   binding: bindingSleepEnd,   errorKey: "sleepEnd")
            }

            // Duration badge
            if let duration = draft.ncSleepDurationText() {
                HStack(spacing: 8) {
                    Image(systemName: "timer")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accent)
                    Text(duration)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(accent.opacity(0.10), in: Capsule())
                .overlay(Capsule().stroke(accent.opacity(0.35), lineWidth: 1))
                .shadow(color: accent.opacity(0.18), radius: 8, x: 0, y: 3)
                .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
        }
    }

    // MARK: - Sleep Time Cell

    @ViewBuilder
    private func sleepTimeCell(label: String, binding: Binding<Date>, errorKey: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            DiaryFieldChrome.requiredLabel(label)
            DatePicker("", selection: binding, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .tint(accent)
            DiaryFieldChrome.InlineError(
                message: validation[errorKey],
                show: showValidation && validation[errorKey] != nil
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
        )
        .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 6, x: 0, y: 2)
    }

    private var bindingSleepStart: Binding<Date> {
        Binding(get: { draft.sleepStart ?? Date() }, set: { draft.sleepStart = $0 })
    }

    private var bindingSleepEnd: Binding<Date> {
        Binding(get: { draft.sleepEnd ?? Date() }, set: { draft.sleepEnd = $0 })
    }
}
