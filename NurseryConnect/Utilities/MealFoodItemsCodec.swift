//
//  MealFoodItemsCodec.swift
//  NurseryConnect
//
//  Purpose: Encode/decode persisted meal food item lists as JSON strings.
//  Created by Thihansi Gunawardena on 2026-04-10.
//

import Foundation

enum MealFoodItemsCodec {
    /// Encodes trimmed non-empty food labels for SwiftData storage.
    static func encode(_ items: [String]) -> String? {
        let trimmed = items
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !trimmed.isEmpty else { return nil }
        guard let data = try? JSONEncoder().encode(trimmed) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// Decodes stored JSON into food labels.
    static func decode(_ raw: String?) -> [String] {
        guard let raw, let data = raw.data(using: .utf8) else { return [] }
        guard let decoded = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return decoded
    }
}
