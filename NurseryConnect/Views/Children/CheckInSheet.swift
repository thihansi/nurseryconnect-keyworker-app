//
//  CheckInSheet.swift
//  NurseryConnect
//
//  Purpose: Bottom-sheet check-in form for today's attendance record.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - CheckInSheet

struct CheckInSheet: View {
    let childFirstName: String
    let checkInTime: Date
    let collectors: [AuthorisedCollector]
    let showsDragHandle: Bool
    @Binding var draft: AttendanceCheckInDraft
    let onSelectCollector: (AuthorisedCollector) -> Void
    let onUseSomeoneElse: () -> Void
    let onConfirm: () -> Void

    init(
        childFirstName: String,
        checkInTime: Date,
        collectors: [AuthorisedCollector],
        showsDragHandle: Bool = true,
        draft: Binding<AttendanceCheckInDraft>,
        onSelectCollector: @escaping (AuthorisedCollector) -> Void,
        onUseSomeoneElse: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) {
        self.childFirstName = childFirstName
        self.checkInTime = checkInTime
        self.collectors = collectors
        self.showsDragHandle = showsDragHandle
        self._draft = draft
        self.onSelectCollector = onSelectCollector
        self.onUseSomeoneElse = onUseSomeoneElse
        self.onConfirm = onConfirm
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                        // ── Drag handle ───────────────────────────────────────
                        if showsDragHandle {
                            dragHandle
                        }

                        // ── Header ────────────────────────────────────────────
                        sheetHeader
                            .padding(.top, 6)
                            .padding(.bottom, 20)

                        // ── Time display ──────────────────────────────────────
                        timeDisplay
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .ncLiquidGlassCard(radius: 22)
                            .padding(.bottom, 14)

                        // ── Authorised Collectors ─────────────────────────────
                        collectorsSection
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .ncLiquidGlassCard(radius: 22)
                            .padding(.bottom, 12)

                        // ── Someone else field (conditional) ──────────────────
                        if draft.isUsingSomeoneElse {
                            someoneElseField
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .ncLiquidGlassCard(radius: 22)
                                .padding(.bottom, 12)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }

                        // ── Handover notes ────────────────────────────────────
                        handoverNotesField
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .ncLiquidGlassCard(radius: 22)
                            .padding(.bottom, 16)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .background { backgroundLayer }
        .frame(maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
            confirmButton
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            .padding(.bottom, 96)
        }
    }

    // MARK: - Drag Handle

    private var dragHandle: some View {
        Capsule()
            .fill(Color(hex: "#A898FF").opacity(0.55))
            .frame(width: 40, height: 4)
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
            .padding(.bottom, 4)
    }

    // MARK: - Sheet Header

    private var sheetHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.primaryTeal.opacity(0.22), Color(hex: "#6DD0FF").opacity(0.14)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.primaryTeal.opacity(0.25), lineWidth: 1))
                Image(systemName: "door.right.hand.open")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.primaryTeal)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Check In")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
                Text(childFirstName)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#252A5A"))
            }
            Spacer()
        }
    }

    // MARK: - Time Display

    private var timeDisplay: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.primaryTeal.opacity(0.20), Color(hex: "#6DD0FF").opacity(0.10)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color.primaryTeal.opacity(0.22), lineWidth: 1))
                Image(systemName: "clock.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.primaryTeal, Color(hex: "#0D98A6")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("CHECK-IN TIME")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(1.2)
                Text(checkInTime.ncFormattedShortTime())
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color(hex: "#252A5A"))
            }
            Spacer()
            Text("AUTO")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.primaryTeal)
                .tracking(1.2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.primaryTeal.opacity(0.10), in: Capsule())
                .overlay(Capsule().stroke(Color.primaryTeal.opacity(0.25), lineWidth: 0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Collectors Section

    private var collectorsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                Text("AUTHORISED COLLECTORS")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
            }

            ForEach(collectors) { collector in
                let isSelected = draft.selectedCollectorId == collector.id
                NCCollectorCard(
                    collector: collector,
                    isSelected: isSelected,
                    action: { onSelectCollector(collector) }
                )
            }
            if collectors.isEmpty {
                Text("No authorised collectors yet. Use \"Someone else\" for now.")
                    .font(.subheadline)
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .padding(.horizontal, 2)
            }

            // "Someone else" — visually secondary
            Button(action: onUseSomeoneElse) {
                HStack(spacing: 8) {
                    Image(systemName: draft.isUsingSomeoneElse ? "xmark.circle.fill" : "plus.circle")
                        .font(.system(size: 14, weight: .medium))
                    Text("Someone else")
                        .font(.subheadline.weight(.medium))
                }
                .foregroundStyle(Color(hex: "#6B74A8"))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    draft.isUsingSomeoneElse
                        ? Color(hex: "#FF8AC6").opacity(0.08)
                        : Color(hex: "#A898FF").opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            draft.isUsingSomeoneElse
                                ? Color(hex: "#FF8AC6").opacity(0.30)
                                : Color(hex: "#A898FF").opacity(0.22),
                            lineWidth: 1
                        )
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
    }

    // MARK: - Someone Else Field

    private var someoneElseField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "person.badge.plus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                Text("DROPPED OFF BY")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
                Text("*").font(.system(size: 11, weight: .bold)).foregroundStyle(Color(hex: "#FF8AC6"))
            }
            TextField("Full name", text: $draft.droppedOffBy)
                .textInputAutocapitalization(.words)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(ncInputBackground)
        }
    }

    // MARK: - Handover Notes

    private var handoverNotesField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "note.text")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                Text("HANDOVER NOTES")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
            }
            TextField("Optional notes", text: $draft.handoverNotes, axis: .vertical)
                .lineLimit(2, reservesSpace: true)
                .font(.subheadline)
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(ncInputBackground)
        }
    }

    // MARK: - Confirm Button

    private var confirmButton: some View {
        Button(action: onConfirm) {
            Label(
                draft.isValid ? "Confirm Check In" : "Select a Collector",
                systemImage: "checkmark"
            )
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                Group {
                    if draft.isValid {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#9A90F7"), Color(hex: "#7A6EEF")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(hex: "#A8B0C0"))
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(draft.isValid ? 0.28 : 0), lineWidth: 1)
            )
            .shadow(
                color: Color(hex: "#8E82F4").opacity(draft.isValid ? 0.22 : 0),
                radius: 10,
                x: 0,
                y: 6
            )
        }
        .buttonStyle(.plain)
        .disabled(!draft.isValid)
        .animation(.easeInOut(duration: 0.18), value: draft.isValid)
    }

    // MARK: - Shared input background

    private var ncInputBackground: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.white.opacity(0.99))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color(hex: "#D7DBF2"), Color(hex: "#C8CEE6")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
    }

    private var backgroundLayer: some View {
        LinearGradient(
            colors: [Color(hex: "#F3F4FF"), Color(hex: "#EEF0FF")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// MARK: - NCCollectorCard (shared by CheckIn + CheckOut)

struct NCCollectorCard: View {
    let collector: AuthorisedCollector
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(isSelected
                            ? LinearGradient(
                                colors: [Color.primaryTeal.opacity(0.22), Color(hex: "#6DD0FF").opacity(0.12)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                              )
                            : LinearGradient(
                                colors: [Color(hex: "#A898FF").opacity(0.12), Color(hex: "#A898FF").opacity(0.06)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                              )
                        )
                        .frame(width: 38, height: 38)
                        .overlay(
                            Circle().stroke(
                                isSelected ? Color.primaryTeal.opacity(0.45) : Color(hex: "#A898FF").opacity(0.20),
                                lineWidth: 1.2
                            )
                        )
                    Image(systemName: "person.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.primaryTeal : Color(hex: "#8A94C8"))
                }

                // Name + relationship
                VStack(alignment: .leading, spacing: 3) {
                    Text(collector.name)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: isSelected ? "#1A2050" : "#252A5A"))
                    Text(AttendanceRelationship(rawValue: collector.relationship)?.displayTitle ?? collector.relationship)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(hex: isSelected ? "#4AABB8" : "#8A94C8"))
                }

                Spacer()

                // Selection ring / checkmark
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.primaryTeal)
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Circle()
                        .strokeBorder(Color(hex: "#C8CAE0"), lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(collectorCardBackground(isSelected: isSelected))
            .scaleEffect(isSelected ? 1.015 : 1)
            .shadow(
                color: isSelected ? Color.primaryTeal.opacity(0.24) : Color.black.opacity(0.10),
                radius: isSelected ? 16 : 8,
                x: 0, y: isSelected ? 8 : 3
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.30, dampingFraction: 0.70), value: isSelected)
    }

    private func collectorCardBackground(isSelected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.white.opacity(0.99))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        isSelected
                            ? LinearGradient(
                                colors: [Color.primaryTeal.opacity(0.50), Color.primaryTeal.opacity(0.20)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                              )
                            : LinearGradient(
                                colors: [Color(hex: "#D7DBF2"), Color(hex: "#C8CEE6")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                              ),
                        lineWidth: isSelected ? 1.4 : 1
                    )
            )
    }
}
