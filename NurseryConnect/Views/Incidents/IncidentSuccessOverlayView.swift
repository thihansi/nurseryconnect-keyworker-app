//
//  IncidentSuccessOverlayView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

struct IncidentSuccessOverlayView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.ncSuccess)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Incident Report Submitted")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.ncTextPrimary)
                    Text("Sent to manager for review.")
                        .font(.caption)
                        .foregroundStyle(Color.ncTextSecondary)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.ncBorder, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 3)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }
}
