//
//  ScheduledTaskCardStack.swift
//  NurseryConnect
//
//  Purpose: Layered diary task deck with completion and done history.
//

import SwiftUI
import UIKit

// MARK: - ScheduledTaskCardStack

struct ScheduledTaskCardStack: View {
    let pendingEntries: [DiaryEntry]
    let completedEntries: [DiaryEntry]
    let newEntryAnimationToken: Int
    let onPromote: (UUID) -> Void
    let onMarkComplete: (UUID) -> Void
    let onMarkPending: (UUID) -> Void
    let onUpdateNotes: (UUID, String) -> Void
    let onDelete: (UUID) -> Void
    let onAddNote: (UUID) -> Void
    let onEdit: (UUID) -> Void
    let onOpenEntry: (DiaryEntry) -> Void

    @Namespace private var cardNamespace
    @State private var localNotes: [UUID: String] = [:]
    @State private var confettiCardId: UUID?
    @State private var checkmarkCardId: UUID?

    private let activeCardHeight: CGFloat = 220
    private let peekStripHeight: CGFloat = 76
    private let peekOffset: CGFloat = 72
    private let springAnimation = Animation.spring(response: 0.38, dampingFraction: 0.72)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Schedule")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.textPrimary)

            if pendingEntries.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle.fill",
                    title: "All caught up",
                    message: "No pending diary tasks right now."
                )
            } else {
                pendingStack
            }

            if !completedEntries.isEmpty {
                doneSection
            }
        }
    }

    // MARK: - Pending stack

    private var pendingStack: some View {
        ZStack(alignment: .top) {
            ForEach(Array(pendingEntries.enumerated().reversed()), id: \.element.id) { index, entry in
                scheduledCard(entry: entry, index: index)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .frame(height: totalStackHeight, alignment: .top)
    }

    @ViewBuilder
    private func scheduledCard(entry: DiaryEntry, index: Int) -> some View {
        let isActive = index == 0
        ScheduledDiaryEntryCard(
            entry: entry,
            isActive: isActive,
            showsCheckmarkStamp: checkmarkCardId == entry.id,
            notesText: bindingForNotes(entry),
            symbolAnimationToken: newEntryAnimationToken,
            onMarkComplete: { markComplete(entry.id) }
        )
        .matchedGeometryEffect(id: entry.id, in: cardNamespace)
        .frame(height: activeCardHeight, alignment: .top)
        .clipped()
        .frame(height: isActive ? activeCardHeight : peekStripHeight, alignment: .top)
        .scaleEffect(1.0 - CGFloat(index) * 0.015, anchor: .top)
        .offset(y: CGFloat(index) * peekOffset)
        .zIndex(Double(pendingEntries.count - index))
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(springAnimation) {
                if isActive {
                    onOpenEntry(entry)
                } else {
                    onPromote(entry.id)
                }
            }
        }
        .contextMenu {
            Button("Edit", systemImage: "square.and.pencil") { onEdit(entry.id) }
            Button("Add Note", systemImage: "note.text.badge.plus") { onAddNote(entry.id) }
            Button("Delete", systemImage: "trash", role: .destructive) { onDelete(entry.id) }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard isActive, value.translation.width > 90 else { return }
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    markComplete(entry.id)
                }
        )
        .overlay {
            if confettiCardId == entry.id {
                ConfettiBurstView()
                    .allowsHitTesting(false)
            }
        }
        .animation(springAnimation, value: pendingEntries.map(\.id))
    }

    private var totalStackHeight: CGFloat {
        activeCardHeight + CGFloat(max(0, pendingEntries.count - 1)) * peekOffset
    }

    // MARK: - Done section

    private var doneSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Done")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
            ForEach(completedEntries, id: \.id) { entry in
                ScheduledDiaryEntryCard(
                    entry: entry,
                    isActive: false,
                    showsCheckmarkStamp: false,
                    notesText: .constant(entry.scheduleNotes),
                    symbolAnimationToken: newEntryAnimationToken,
                    onMarkComplete: { onMarkPending(entry.id) }
                )
                .frame(height: peekStripHeight)
                .overlay(alignment: .topTrailing) {
                    if let completedAt = entry.completedAt {
                        Text(completedAt.ncFormattedShortTime())
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.78), in: Capsule())
                            .padding(10)
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func bindingForNotes(_ entry: DiaryEntry) -> Binding<String> {
        Binding(
            get: { localNotes[entry.id] ?? entry.scheduleNotes },
            set: { newValue in
                localNotes[entry.id] = newValue
                onUpdateNotes(entry.id, newValue)
            }
        )
    }

    private func markComplete(_ id: UUID) {
        withAnimation(springAnimation) {
            checkmarkCardId = id
            confettiCardId = id
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            onMarkComplete(id)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            withAnimation(springAnimation) {
                confettiCardId = nil
                checkmarkCardId = nil
            }
        }
    }
}

// MARK: - ScheduledDiaryEntryCard

private struct ScheduledDiaryEntryCard: View {
    let entry: DiaryEntry
    let isActive: Bool
    let showsCheckmarkStamp: Bool
    @Binding var notesText: String
    let symbolAnimationToken: Int
    let onMarkComplete: () -> Void

    private let cardCornerRadius: CGFloat = 22

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
                .frame(height: 76, alignment: .top)

            if isActive {
                Divider()
                    .opacity(0.2)
                    .padding(.vertical, 8)
                expandedContent
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((entry.entryType ?? .activity).cardColor, in: RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous))
        .shadow(
            color: Color.black.opacity(isActive ? 0.15 : 0.08),
            radius: isActive ? 16 : 8,
            y: isActive ? 8 : 4
        )
        .modifier(ShimmerModifier(isActive: !entry.isCompleted))
    }

    private var headerRow: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: (entry.entryType ?? .activity).iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.72))
                .symbolEffect(.bounce, value: symbolAnimationToken)
                .frame(width: 36, height: 36)
                .background(Color.white.opacity(0.5), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.scheduleTitle)
                    .font(.headline.weight(.semibold))
                    .lineLimit(1)
                Text(entry.scheduleNotes.isEmpty ? (entry.entryType?.displayTitle ?? "Task") : entry.scheduleNotes)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.black.opacity(0.62))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 6) {
                Text(entry.timestamp.ncFormattedShortTime())
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.62), in: Capsule())
                if showsCheckmarkStamp {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title3)
                        .foregroundStyle(Color.green)
                }
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: showsCheckmarkStamp)
    }

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Add notes...", text: $notesText, axis: .vertical)
                .font(.subheadline)
                .textFieldStyle(.plain)
                .padding(12)
                .background(Color.white.opacity(0.68), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .lineLimit(2...5)

            Button(action: onMarkComplete) {
                Text("Mark Complete")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.primaryTeal, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Shimmer

private struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay {
                if isActive {
                    GeometryReader { proxy in
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0),
                                Color.white.opacity(0.28),
                                Color.white.opacity(0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: proxy.size.width * 0.6)
                        .rotationEffect(.degrees(16))
                        .offset(x: proxy.size.width * phase)
                        .onAppear {
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.72).repeatForever(autoreverses: false)) {
                                phase = 1.2
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
            }
    }
}

// MARK: - ConfettiBurstView

private struct ConfettiBurstView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<14, id: \.self) { idx in
                Circle()
                    .fill(idx % 2 == 0 ? Color.primaryTeal : Color.white)
                    .frame(width: 8, height: 8)
                    .offset(x: animate ? CGFloat.random(in: -80...80) : 0, y: animate ? CGFloat.random(in: -80...80) : 0)
                    .opacity(animate ? 0 : 1)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                animate = true
            }
        }
    }
}

