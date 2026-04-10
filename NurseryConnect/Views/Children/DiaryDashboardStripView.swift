//
//  DiaryDashboardStripView.swift
//  NurseryConnect
//
//  Purpose: Horizontal diary metric strip with glass summary cards.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - DiaryDashboardStripView

/// Horizontal strip of today's diary summary metrics.
struct DiaryDashboardStripView: View {
    /// Source entries for metrics.
    let entries: [DiaryEntry]
    /// Child profile (reserved for future personalization).
    let child: Child

    /// Main strip body.
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 12) {
                MoodSummaryCard(entries: entries)
                MealConsumptionCard(entries: entries)
                ActivityCountCard(entries: entries)
                LastNappyCard(entries: entries)
                SleepCard(entries: entries)
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - Dashboard Cards

/// Mood ring card.
private struct MoodSummaryCard: View {
    let entries: [DiaryEntry]
    private var mood: MoodRating? { entries.sorted { $0.timestamp > $1.timestamp }.first { $0.moodRating != nil }?.moodRating }
    var body: some View { DashboardCard(title: "Mood Today") { MoodRingView(mood: mood) } }
}

/// Meal card with vertical consumption bar.
private struct MealConsumptionCard: View {
    let entries: [DiaryEntry]
    private var mealEntry: DiaryEntry? { entries.sorted { $0.timestamp > $1.timestamp }.first { $0.entryType == .meal } }
    private var fraction: CGFloat {
        guard let consumption = mealEntry?.mealConsumption else { return 0 }
        switch consumption {
        case .all: return 1.0
        case .most: return 0.8
        case .half: return 0.5
        case .little: return 0.3
        case .none, .refused: return 0.0
        }
    }
    private var caption: String {
        let meal = mealEntry?.mealSlot?.displayTitle ?? "No meal"
        if let fluids = mealEntry?.fluidIntakeMl { return "\(meal) · \(fluids)ml" }
        return meal
    }
    var body: some View { DashboardCard(title: caption) { VerticalFractionBar(fraction: fraction) } }
}

/// Activity count card.
private struct ActivityCountCard: View {
    let entries: [DiaryEntry]
    private var count: Int { entries.filter { $0.entryType == .activity }.count }
    var body: some View {
        DashboardCard(title: "Activities") {
            VStack(spacing: 2) {
                Text("\(count)").font(.title.bold())
                Image(systemName: "figure.run").foregroundStyle(.secondary)
            }
        }
    }
}

/// Last nappy recency card.
private struct LastNappyCard: View {
    let entries: [DiaryEntry]
    private var latest: DiaryEntry? { entries.sorted { $0.timestamp > $1.timestamp }.first { $0.entryType == .nappy } }
    var body: some View {
        DashboardCard(title: "Last Nappy") {
            VStack(spacing: 4) {
                Image(systemName: "clock").foregroundStyle(.secondary)
                Text(latest?.timestamp.timeAgoShort() ?? "None logged").font(.caption.weight(.semibold))
            }
        }
    }
}

/// Sleep duration summary card.
private struct SleepCard: View {
    let entries: [DiaryEntry]
    private var totalMinutes: Int { entries.filter { $0.entryType == .sleep }.reduce(0) { $0 + max(0, Int(($1.sleepEnd ?? $1.timestamp).timeIntervalSince($1.sleepStart ?? $1.timestamp) / 60)) } }
    private var fraction: Double { min(Double(totalMinutes) / 120.0, 1.0) }
    private var label: String { "Sleep · \(totalMinutes / 60)h \(totalMinutes % 60)m" }
    var body: some View { DashboardCard(title: label) { SleepArcView(fraction: fraction) } }
}

// MARK: - Card Building Blocks

/// Shared glass card wrapper.
private struct DashboardCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(spacing: 8) {
            content().frame(height: 50)
            Text(title).font(.caption).lineLimit(2).multilineTextAlignment(.center)
        }
        .padding(10)
        .frame(width: 120, height: 90)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1) }
    }
}

/// Mood ring content.
private struct MoodRingView: View {
    let mood: MoodRating?
    var body: some View {
        ZStack {
            Circle().stroke(Color.secondary.opacity(0.2), lineWidth: 6)
            Circle().trim(from: 0, to: mood?.ringFraction ?? 0).stroke(Color.primaryTeal, style: StrokeStyle(lineWidth: 6, lineCap: .round)).rotationEffect(.degrees(-90))
            Group {
                if let mood {
                    Image(systemName: mood.sfSymbolName)
                        .font(.title3)
                        .foregroundStyle(Color.primaryTeal)
                } else {
                    Text("—")
                        .font(.title3)
                        .foregroundStyle(Color.secondary)
                }
            }
        }.padding(4)
    }
}

/// Fraction bar content.
private struct VerticalFractionBar: View {
    let fraction: CGFloat
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.secondary.opacity(0.15))
            .frame(width: 26, height: 50)
            .overlay(alignment: .bottom) { RoundedRectangle(cornerRadius: 8).fill(Color.primaryTeal).frame(width: 26, height: max(0, 50 * fraction)) }
    }
}

/// Sleep arc content.
private struct SleepArcView: View {
    let fraction: Double
    var body: some View {
        Circle().trim(from: 0, to: fraction).stroke(Color.blue, style: StrokeStyle(lineWidth: 6, lineCap: .round)).rotationEffect(.degrees(-90)).padding(8)
    }
}
