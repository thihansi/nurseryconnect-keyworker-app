//
//  KeyworkerAvatarView.swift
//  NurseryConnect
//
//  Purpose: Compact initials avatar used in the navigation bar.
//  Created by Thihansi Gunawardena on 2026-04-12.
//

import SwiftUI

struct KeyworkerAvatarView: View {
    let initials: String

    var body: some View {
        Circle()
            .fill(Color.ncPrimary.opacity(0.72))
            .frame(width: 32, height: 32)
            .overlay {
                Text(initials)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .accessibilityLabel("Profile")
    }
}
