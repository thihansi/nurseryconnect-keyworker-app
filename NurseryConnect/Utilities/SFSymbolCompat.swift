//
//  SFSymbolCompat.swift
//  NurseryConnect
//
//  Purpose: Resolves SF Symbol names across OS versions when glyph availability
//           differs by release (e.g. camera-slash variants vs. fallback).
//  Author: Thihansi Gunawardena
//  Date: 2026-04-19
//

import UIKit

// MARK: - SFSymbolCompat

/// Runtime-checked SF Symbol names so older devices don’t log missing glyphs at runtime.
enum SFSymbolCompat {

    /// First symbol in `candidates` that exists on this OS; otherwise `"nosign"`.
    private static func firstAvailable(_ candidates: String...) -> String {
        for name in candidates where UIImage(systemName: name) != nil {
            return name
        }
        return "nosign"
    }

    /// Photography consent withheld — prefers camera/photo slash variants when shipped on this OS.
    static let noPhotoConsent: String = firstAvailable(
        "camera.slash.fill",
        "camera.slash",
        "photo.slash.fill",
        "photo.slash",
        "nosign"
    )
}
