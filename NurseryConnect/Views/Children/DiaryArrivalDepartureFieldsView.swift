//
//  DiaryArrivalDepartureFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for arrival/departure diary entry creation.
//  Light Liquid Glass aesthetic.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiaryArrivalDepartureFieldsView

/// Field group for arrival and departure diary entries.
struct DiaryArrivalDepartureFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Handover Notes")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(hex: "#252A5A"))
                DiaryFieldChrome.optionalCaption()
            }

            ZStack(alignment: .topLeading) {
                if draft.details.isEmpty {
                    Text("Handover notes…")
                        .foregroundStyle(Color(hex: "#9BA3C8"))
                        .font(.body)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $draft.details)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(Color(hex: "#252A5A"))
                    .tint(Color(hex: "#A898FF"))
                    .frame(minHeight: 110)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
            }
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)

            if showValidation, let message = validation["details"] {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption.weight(.semibold))
                    Text(message)
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(Color(hex: "#FF8880"))
            }
        }
    }
}
