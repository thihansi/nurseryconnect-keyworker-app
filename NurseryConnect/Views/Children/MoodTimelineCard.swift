//
//  MoodTimelineCard.swift
//  NurseryConnect
//
//  Purpose: Minimal timeline UI for arrival/midday/departure mood logging.
//

import SwiftUI

// MARK: - MoodPickerContext

struct MoodPickerContext: Identifiable, Sendable {
    let id = UUID()
    let slotKey: String
}

// MARK: - MoodTimelineCard

struct MoodTimelineCard: View {
    let mood: (arrival: String?, midday: String?, departure: String?)
    let onTapSlot: (String) -> Void

    @State private var showEmojiPicker: MoodPickerContext?

    private let slots: [(key: String, label: String, icon: String, hour: Int)] = [
        ("arrival", "Arrival", "sunrise.fill", 8),
        ("midday", "Midday", "sun.max.fill", 12),
        ("departure", "Departure", "moon.fill", 16)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Wellbeing", systemImage: "heart.fill")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)

            HStack(spacing: 10) {
                ForEach(slots, id: \.key) { slot in
                    moodSlotButton(slot: slot)
                }
            }
        }
        .padding(18)
        .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 12, y: 4)
        .sheet(item: $showEmojiPicker) { context in
            MoodEmojiPickerSheet(slotKey: context.slotKey) { emoji in
                onTapSlot(emoji)
                showEmojiPicker = nil
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func moodSlotButton(slot: (key: String, label: String, icon: String, hour: Int)) -> some View {
        let emoji = emojiForSlot(slot.key)
        let isRecorded = emoji != nil

        return Button {
            showEmojiPicker = MoodPickerContext(slotKey: slot.key)
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isRecorded ? Color.primaryTeal.opacity(0.12) : Color.gray.opacity(0.08))
                        .frame(width: 56, height: 56)
                    if let emoji {
                        Text(emoji)
                            .font(.system(size: 30))
                    } else {
                        VStack(spacing: 2) {
                            Image(systemName: slot.icon)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.gray.opacity(0.4))
                            Image(systemName: "plus")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color.gray.opacity(0.4))
                        }
                    }
                }

                Text(slot.label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isRecorded ? Color.textPrimary : Color.textSecondary)

                if isRecorded {
                    Text("Logged")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.primaryTeal)
                } else {
                    Text("Tap to log")
                        .font(.caption2)
                        .foregroundStyle(Color.gray.opacity(0.5))
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func emojiForSlot(_ key: String) -> String? {
        switch key {
        case "arrival": return mood.arrival
        case "midday": return mood.midday
        case "departure": return mood.departure
        default: return nil
        }
    }
}

// MARK: - MoodEmojiPickerSheet

struct MoodEmojiPickerSheet: View {
    let slotKey: String
    let onSelect: (String) -> Void

    private let options: [(emoji: String, label: String, color: Color)] = [
        ("😊", "Happy", Color(hex: "#4CAF50")),
        ("🙂", "Settled", Color(hex: "#8BC34A")),
        ("😕", "Unsettled", Color(hex: "#FF9800")),
        ("😢", "Upset", Color(hex: "#F44336")),
        ("🤒", "Unwell", Color(hex: "#9C27B0"))
    ]

    var body: some View {
        VStack(spacing: 20) {
            Text("How is the child feeling?")
                .font(.headline.weight(.semibold))
                .padding(.top, 8)

            HStack(spacing: 12) {
                ForEach(options, id: \.emoji) { option in
                    Button {
                        onSelect(option.emoji)
                    } label: {
                        VStack(spacing: 6) {
                            Text(option.emoji)
                                .font(.system(size: 38))
                                .frame(width: 60, height: 60)
                                .background(option.color.opacity(0.12), in: Circle())
                            Text(option.label)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 20)
    }
}

