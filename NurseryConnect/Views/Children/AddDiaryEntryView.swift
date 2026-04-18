//
//  AddDiaryEntryView.swift
//  NurseryConnect
//
//  Purpose: Modal sheet to capture a new diary entry with validation.
//  Created by Thihansi Gunawardena on 2026-03-30.
//

import SwiftData
import SwiftUI

// MARK: - AddDiaryEntryView

/// Sheet used from quick log and the child diary screen.
struct AddDiaryEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @StateObject private var diaryViewModel: DiaryViewModel
    @State private var draft: DiaryEntryDraft
    @State private var validation: [String: String] = [:]
    @State private var didAttemptSave = false
    @State private var loggedAtCapture = Date()
    @State private var showSuccessFlash = false
    @State private var meshPhase: CGFloat = 0

    private let child: Child

    init(modelContext: ModelContext, child: Child, initialType: DiaryEntryType) {
        self.child = child
        _diaryViewModel = StateObject(wrappedValue: DiaryViewModel(childId: child.id, modelContext: modelContext))
        _draft = State(initialValue: DiaryEntryDraft.empty(childId: child.id, entryType: initialType))
    }

    var body: some View {
        NavigationStack {
            // Background is a .background modifier so orb circles
            // don't affect layout sizing (avoids off-screen clipping).
            ScrollView {
                VStack(spacing: 18) {
                    loggedAtSection
                    entryTypeSection
                    dynamicFormSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 36)
            }
            .scrollContentBackground(.hidden)
            .background { backgroundLayer }
            .overlay {
                if showSuccessFlash {
                    successOverlay
                }
            }
            .navigationTitle("New Diary Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color(hex: "#6B74A8"))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    saveButton
                }
            }
        }
        .onAppear {
            loggedAtCapture = Date()
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: true)) {
                meshPhase = 1
            }
        }
    }

    // MARK: - Background (light canvas + orbs)
    // Uses GeometryReader so orbs are positioned relative to screen
    // without contributing to the parent layout's size.

    private var backgroundLayer: some View {
        GeometryReader { geo in
            ZStack {
                // semantic.background.canvas.light — #EEF0FF
                Color(hex: "#EEF0FF")

                // Near-white lavender wash
                LinearGradient(
                    colors: [
                        Color(hex: "#F3F4FF").opacity(0.90),
                        Color(hex: "#EEF0FF").opacity(0.80)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Orb: blossom — top-left
                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#FF8AC6").opacity(0.38), .clear],
                        center: .center, startRadius: 0, endRadius: 160
                    ))
                    .frame(width: 320, height: 320)
                    .blur(radius: 60)
                    .position(
                        x: geo.size.width * 0.15 + meshPhase * 20,
                        y: geo.size.height * 0.12 + meshPhase * 15
                    )
                    .allowsHitTesting(false)

                // Orb: lavender — upper-right
                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#A898FF").opacity(0.30), .clear],
                        center: .center, startRadius: 0, endRadius: 180
                    ))
                    .frame(width: 360, height: 360)
                    .blur(radius: 60)
                    .position(
                        x: geo.size.width * 0.82 - meshPhase * 15,
                        y: geo.size.height * 0.35 - meshPhase * 10
                    )
                    .allowsHitTesting(false)

                // Orb: sky — bottom
                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "#6DD0FF").opacity(0.24), .clear],
                        center: .center, startRadius: 0, endRadius: 140
                    ))
                    .frame(width: 280, height: 280)
                    .blur(radius: 60)
                    .position(
                        x: geo.size.width * 0.35 + meshPhase * 10,
                        y: geo.size.height * 0.78 + meshPhase * 12
                    )
                    .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Success Overlay

    private var successOverlay: some View {
        ZStack {
            // Light pastel veil instead of dark dimming.
            LinearGradient(
                colors: [
                    Color(hex: "#F7F4FF").opacity(0.78),
                    Color(hex: "#EEF6FF").opacity(0.74)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .background(.ultraThinMaterial.opacity(0.55))
            .ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    // Ambient pastel success glow
                    Circle()
                        .fill(Color(hex: "#88EBC6").opacity(0.28))
                        .frame(width: 104, height: 104)
                        .blur(radius: 18)

                    Circle()
                        .fill(Color.white.opacity(0.95))
                        .frame(width: 78, height: 78)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color(hex: "#6BE2B2"), Color(hex: "#9A90F7")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        }
                        .overlay {
                            Circle()
                                .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
                                .padding(4)
                        }
                        .shadow(color: Color.ncStatusSuccess.opacity(0.28), radius: 12, x: 0, y: 6)

                    Image(systemName: "checkmark")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "#3FC98F"))
                }

                VStack(spacing: 7) {
                    Text("Entry Saved")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Color.ncTextPrimary)
                    Text("The child's diary has been securely updated.")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.ncTextSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 32)
            .padding(.bottom, 34)
            .frame(maxWidth: 312)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.white.opacity(0.9))
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(.ultraThinMaterial.opacity(0.5))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#EDE8FF").opacity(0.35),
                                        Color(hex: "#E8FFF5").opacity(0.28)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.8), lineWidth: 1)
                    }
            )
            .shadow(color: Color(hex: "#9A90F7").opacity(0.18), radius: 24, x: 0, y: 12)
            .transition(.asymmetric(
                insertion: .scale(scale: 0.85).combined(with: .opacity).animation(.spring(response: 0.45, dampingFraction: 0.7)),
                removal: .scale(scale: 0.95).combined(with: .opacity).animation(.easeIn(duration: 0.2))
            ))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Success: Entry saved. The child's diary has been securely updated.")
        }
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            attemptSave()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                Text("Save")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .frame(height: 36)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#9A90F7"), Color(hex: "#7A6EEF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .stroke(Color(hex: "#C9C1FF").opacity(0.45), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#8E82F4").opacity(0.22), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("DiarySaveEntryButton")
    }

    // MARK: - Logged At Section

    private var loggedAtSection: some View {
        HStack(spacing: 14) {
            // Icon badge
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#A898FF").opacity(0.18), Color(hex: "#6DD0FF").opacity(0.12)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)
                    .overlay(Circle().stroke(Color(hex: "#A898FF").opacity(0.25), lineWidth: 1))

                Image(systemName: "clock.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "#A898FF"), Color(hex: "#6DD0FF")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("LOGGED AT")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "#A898FF"))
                    .tracking(1.4)
                Text(loggedAtCapture.ncFormattedDateTime())
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color(hex: "#252A5A"))
            }

            Spacer(minLength: 0)
            TimestampComplianceInfoButton()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .ncLiquidGlassCard()
    }

    // MARK: - Entry Type Section

    private var entryTypeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "square.grid.2x2.fill", label: "ENTRY TYPE", accentHex: "#A898FF")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(DiaryEntryType.formSelectableCases, id: \.self) { type in
                        EntryTypeChip(
                            type: type,
                            isSelected: draft.entryType == type
                        ) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                                draft = DiaryEntryDraft.empty(childId: child.id, entryType: type)
                                validation = [:]
                                didAttemptSave = false
                            }
                        }
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .ncLiquidGlassCard()
    }

    // MARK: - Dynamic Form Section

    private var dynamicFormSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                icon: draft.entryType.icon,
                label: "DETAILS",
                accentHex: draft.entryType.lightAccentHex
            )

            AddDiaryEntryDynamicForm(
                draft: $draft,
                validation: validation,
                showValidation: didAttemptSave,
                child: child
            )
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .ncLiquidGlassCard()
    }

    // MARK: - Section Header

    @ViewBuilder
    private func sectionHeader(icon: String, label: String, accentHex: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color(hex: accentHex))
                .frame(width: 30, height: 30)
                .background(Color(hex: accentHex).opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(Color(hex: accentHex).opacity(0.22), lineWidth: 1)
                )

            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color(hex: "#6B74A8"))
                .tracking(1.4)
        }
    }

    // MARK: - Save Logic

    private func attemptSave() {
        didAttemptSave = true
        validation = diaryViewModel.validateEntry(draft)
        if !validation.isEmpty { return }

        let didSave = diaryViewModel.addEntry(draft)
        if didSave {
            notificationsViewModel.addNotification(
                AppNotification(
                    id: UUID(),
                    type: .diaryAcknowledged,
                    title: "Diary update acknowledged",
                    body: "A diary entry update is ready for parent acknowledgement.",
                    timestamp: Date(),
                    isRead: false,
                    relatedEntityId: draft.childId.uuidString,
                    relatedEntityType: .diaryEntry
                )
            )
            withAnimation(.spring(response: 0.42, dampingFraction: 0.68)) {
                showSuccessFlash = true
            }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(980))
                dismiss()
            }
        }
    }
}

// MARK: - EntryTypeChip

private struct EntryTypeChip: View {
    let type: DiaryEntryType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            isSelected
                                ? LinearGradient(
                                    colors: [
                                        Color(hex: type.lightAccentHex).opacity(0.22),
                                        Color(hex: type.lightAccentHex).opacity(0.10)
                                    ],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                  )
                                : LinearGradient(
                                    colors: [Color.white.opacity(0.80), Color.white.opacity(0.50)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                  )
                        )
                        .frame(width: 54, height: 54)
                        .overlay(
                            Circle()
                                .stroke(
                                    isSelected
                                        ? Color(hex: type.lightAccentHex).opacity(0.55)
                                        : Color.white.opacity(0.80),
                                    lineWidth: isSelected ? 1.5 : 1
                                )
                        )
                        .shadow(
                            color: isSelected
                                ? Color(hex: type.lightAccentHex).opacity(0.28)
                                : Color(hex: "#A898FF").opacity(0.10),
                            radius: isSelected ? 10 : 4,
                            x: 0, y: isSelected ? 5 : 2
                        )

                    Image(systemName: type.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(
                            isSelected
                                ? Color(hex: type.lightAccentHex)
                                : Color(hex: "#9BA3C8")
                        )
                }

                Text(type.label)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(
                        isSelected ? Color(hex: "#252A5A") : Color(hex: "#9BA3C8")
                    )
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 62)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.06 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
        .accessibilityLabel("\(type.label) entry type\(isSelected ? ", selected" : "")")
    }
}

// MARK: - ncLiquidGlassCard view modifier (light mode, matches app)

extension View {
    /// Light Liquid Glass panel matching the app's existing card style.
    func ncLiquidGlassCard(radius: CGFloat = 24) -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(Color(hex: "#F4F1FF"))
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(Color.white.opacity(0.36))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color(hex: "#DDD6FF").opacity(0.9), lineWidth: 1)
                }
            }
            // Lavender-tinted card shadow
            .shadow(color: Color(hex: "#A898FF").opacity(0.15), radius: 18, x: 0, y: 8)
            .shadow(color: Color(hex: "#A898FF").opacity(0.08), radius: 4, x: 0, y: 2)
    }
}

// MARK: - DiaryEntryType light accent hex

extension DiaryEntryType {
    /// Light-mode hex accent matching the design token system for each module.
    var lightAccentHex: String {
        switch self {
        case .activity:  return "#5EFFC0"   // modules.activities.accent.light (mint)
        case .sleep:     return "#6DD0FF"   // modules.sleep.accent.light (sky)
        case .meal:      return "#FFA06E"   // modules.meals.accent.light (peach)
        case .nappy:     return "#5EFFC0"   // mint (reuse activities)
        case .wellbeing: return "#FFD740"   // modules.mood.accent.light (butter)
        case .milestone: return "#A898FF"   // brand.primary.default (lavender)
        case .departure: return "#6DD0FF"   // sky (reuse sleep)
        case .arrival:   return "#FF8AC6"   // brand.gradient.start (blossom)
        }
    }
}

#Preview("AddDiaryEntryView") {
    Text("Run on device or open from Child Diary in simulator for a live preview with SwiftData.")
        .padding()
}
