//
//  CheckOutSheet.swift
//  NurseryConnect
//
//  Purpose: Bottom-sheet checkout form with authorised collector selection.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - CheckOutSheet

struct CheckOutSheet: View {
    let childFirstName: String
    let checkOutTime: Date
    let collectors: [AuthorisedCollector]
    let showsDragHandle: Bool
    @Binding var draft: AttendanceCheckOutDraft
    let onSelectCollector: (AuthorisedCollector) -> Void
    let onUseSomeoneElse: () -> Void
    let onConfirm: () -> Void

    init(
        childFirstName: String,
        checkOutTime: Date,
        collectors: [AuthorisedCollector],
        showsDragHandle: Bool = true,
        draft: Binding<AttendanceCheckOutDraft>,
        onSelectCollector: @escaping (AuthorisedCollector) -> Void,
        onUseSomeoneElse: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) {
        self.childFirstName = childFirstName
        self.checkOutTime = checkOutTime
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
                        if draft.isUnauthorisedPickup {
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

                        // ── Unauthorised warning (conditional) ────────────────
                        if draft.isUnauthorisedPickup && !draft.pickedUpByTrimmed.isEmpty {
                            unauthorisedWarning
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .ncLiquidGlassCard(radius: 22)
                                .padding(.bottom, 12)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }

                        // ── Reason field (conditional) ────────────────────────
                        if draft.isUnauthorisedPickup && !draft.pickedUpByTrimmed.isEmpty {
                            unauthorisedReasonField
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
                        colors: [Color(hex: "#FF8AC6").opacity(0.22), Color(hex: "#A898FF").opacity(0.14)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color(hex: "#FF8AC6").opacity(0.28), lineWidth: 1))
                Image(systemName: "door.left.hand.open")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color(hex: "#FF8AC6"))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Check Out")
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
                        colors: [Color(hex: "#FF8AC6").opacity(0.20), Color(hex: "#A898FF").opacity(0.10)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color(hex: "#FF8AC6").opacity(0.22), lineWidth: 1))
                Image(systemName: "clock.badge.checkmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(hex: "#FF8AC6"))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("CHECK-OUT TIME")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(1.2)
                Text(checkOutTime.ncFormattedShortTime())
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color(hex: "#252A5A"))
            }
            Spacer()
            Text("AUTO")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color(hex: "#FF8AC6"))
                .tracking(1.2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(hex: "#FF8AC6").opacity(0.10), in: Capsule())
                .overlay(Capsule().stroke(Color(hex: "#FF8AC6").opacity(0.25), lineWidth: 0.8))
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
                    Image(systemName: draft.isUnauthorisedPickup ? "xmark.circle.fill" : "plus.circle")
                        .font(.system(size: 14, weight: .medium))
                    Text("Someone else")
                        .font(.subheadline.weight(.medium))
                }
                .foregroundStyle(Color(hex: "#6B74A8"))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    draft.isUnauthorisedPickup
                        ? Color(hex: "#FF8AC6").opacity(0.08)
                        : Color(hex: "#A898FF").opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            draft.isUnauthorisedPickup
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
                Text("PICKED UP BY")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
                Text("*").font(.system(size: 11, weight: .bold)).foregroundStyle(Color(hex: "#FF8AC6"))
            }
            TextField("Full name", text: $draft.pickedUpBy)
                .textInputAutocapitalization(.words)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(ncInputBackground)
        }
    }

    // MARK: - Unauthorised Pickup Warning

    private var unauthorisedWarning: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.14))
                    .frame(width: 34, height: 34)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.orange)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Unauthorised Pickup")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.orange)
                Text("This person is not on the authorised list. Enter a reason and a parent notification will be sent in-app.")
                    .font(.caption)
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .lineSpacing(2)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.orange.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.orange.opacity(0.28), lineWidth: 1)
                )
        )
    }

    // MARK: - Unauthorised Reason Field

    private var unauthorisedReasonField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "text.quote")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                Text("REASON FOR PICKUP")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
                Text("*").font(.system(size: 11, weight: .bold)).foregroundStyle(Color(hex: "#FF8AC6"))
            }
            TextField("Describe why this pickup is being allowed", text: $draft.unauthorisedPickupReason, axis: .vertical)
                .lineLimit(2...4)
                .font(.subheadline)
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(hex: "#FFF5EC"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.orange.opacity(0.28), lineWidth: 1)
                        )
                )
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
                draft.isValid ? "Confirm Check Out" : "Select a Collector",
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
