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
    @Binding var draft: AttendanceCheckOutDraft
    let onSelectCollector: (AuthorisedCollector) -> Void
    let onUseSomeoneElse: () -> Void
    let onConfirm: () -> Void

    // Spring-in entrance animation
    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // ── Drag handle ───────────────────────────────────────
                dragHandle

                // ── Header ────────────────────────────────────────────
                sheetHeader
                    .padding(.top, 6)
                    .padding(.bottom, 20)

                // ── Time display ──────────────────────────────────────
                timeDisplay
                    .padding(.bottom, 22)

                // ── Authorised Collectors ─────────────────────────────
                collectorsSection
                    .padding(.bottom, 18)

                // ── Someone else / unauthorised (conditional) ─────────
                if draft.isUnauthorisedPickup {
                    someoneElseField
                        .padding(.bottom, 12)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // ── Unauthorised warning ──────────────────────────────
                if draft.isUnauthorisedPickup && !draft.pickedUpByTrimmed.isEmpty {
                    unauthorisedWarning
                        .padding(.bottom, 12)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // ── Unauthorised reason ───────────────────────────────
                if draft.isUnauthorisedPickup && !draft.pickedUpByTrimmed.isEmpty {
                    unauthorisedReasonField
                        .padding(.bottom, 18)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // ── Handover notes ────────────────────────────────────
                handoverNotesField
                    .padding(.bottom, 24)

                // ── Confirm button ────────────────────────────────────
                confirmButton
                    .padding(.bottom, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .background { sheetBackground }
        .scaleEffect(appeared ? 1 : 0.96)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                appeared = true
            }
        }
    }

    // MARK: - Drag Handle

    private var dragHandle: some View {
        Capsule()
            .fill(Color(hex: "#A898FF").opacity(0.35))
            .frame(width: 36, height: 4)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            .padding(.bottom, 4)
    }

    // MARK: - Sheet Header

    private var sheetHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            // Icon badge
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color(hex: "#FF8AC6").opacity(0.22), Color(hex: "#A898FF").opacity(0.14)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color(hex: "#FF8AC6").opacity(0.28), lineWidth: 1))

                Image(systemName: "arrow.left.from.line")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color(hex: "#FF8AC6"))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Check Out")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
                Text(childFirstName)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#252A5A"))
            }

            Spacer()
        }
    }

    // MARK: - Time Display (read-only styled)

    private var timeDisplay: some View {
        HStack(spacing: 14) {
            // Glyph
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color(hex: "#FF8AC6").opacity(0.20), Color(hex: "#A898FF").opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color(hex: "#FF8AC6").opacity(0.22), lineWidth: 1))

                Image(systemName: "clock")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(hex: "#FF8AC6"))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("CHECK-OUT TIME")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(1.2)

                Text(checkOutTime.ncFormattedShortTime())
                    .font(.system(size: 26, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color(hex: "#252A5A"))
            }

            Spacer()

            // Read-only pill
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
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.62))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LinearGradient(
                            colors: [Color(hex: "#FF8AC6").opacity(0.08), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.88), Color(hex: "#FF8AC6").opacity(0.20)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        }
        .shadow(color: Color(hex: "#FF8AC6").opacity(0.12), radius: 12, x: 0, y: 6)
        .shadow(color: Color(hex: "#A898FF").opacity(0.08), radius: 3, x: 0, y: 1)
    }

    // MARK: - Collectors Section

    private var collectorsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Section label
            HStack(spacing: 8) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                Text("AUTHORISED COLLECTORS")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(1.0)
            }

            // Collector cards
            ForEach(collectors) { collector in
                let isSelected = draft.selectedCollectorId == collector.id
                CheckOutCollectorCard(
                    collector: collector,
                    isSelected: isSelected,
                    action: { onSelectCollector(collector) }
                )
            }

            // Someone else — secondary CTA
            Button(action: onUseSomeoneElse) {
                HStack(spacing: 8) {
                    Image(systemName: draft.isUnauthorisedPickup ? "xmark.circle.fill" : "plus.circle")
                        .font(.system(size: 14, weight: .semibold))
                    Text(draft.isUnauthorisedPickup ? "Cancel — someone else" : "Someone else")
                        .font(.subheadline.weight(.medium))
                }
                .foregroundStyle(Color(hex: "#6B74A8"))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: "#A898FF").opacity(0.07), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color(hex: "#A898FF").opacity(0.22), lineWidth: 1)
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
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(1.0)
                Text("*")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#FF8AC6"))
            }

            TextField("Full name", text: $draft.pickedUpBy)
                .textInputAutocapitalization(.words)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.65))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.85), Color(hex: "#A898FF").opacity(0.25)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                }
        }
    }

    // MARK: - Unauthorised Pickup Warning

    private var unauthorisedWarning: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 15, weight: .bold))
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
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.orange.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.orange.opacity(0.30), lineWidth: 1)
                )
        }
    }

    // MARK: - Unauthorised Reason Field

    private var unauthorisedReasonField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "text.quote")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                Text("REASON FOR UNAUTHORISED PICKUP")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(0.8)
                Text("*")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: "#FF8AC6"))
            }

            TextField("Describe why this pickup is being allowed", text: $draft.unauthorisedPickupReason, axis: .vertical)
                .lineLimit(2...4)
                .font(.subheadline)
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.65))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.85), Color.orange.opacity(0.28)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                }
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
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .tracking(1.0)
            }

            TextField("Optional notes", text: $draft.handoverNotes, axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .font(.subheadline)
                .foregroundStyle(Color(hex: "#252A5A"))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.65))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.85), Color(hex: "#A898FF").opacity(0.25)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                }
        }
    }

    // MARK: - Confirm Button

    private var confirmButton: some View {
        Button(action: onConfirm) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 17, weight: .bold))
                Text("Confirm Check Out")
                    .font(.headline.weight(.bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(LinearGradient(
                        colors: [Color.primaryTeal, Color(hex: "#0D98A6")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .shadow(color: Color.primaryTeal.opacity(0.38), radius: 14, x: 0, y: 7)
            }
        }
        .buttonStyle(.plain)
        .disabled(!draft.isValid)
        .opacity(draft.isValid ? 1 : 0.42)
        .scaleEffect(draft.isValid ? 1 : 0.97)
        .animation(.spring(response: 0.3, dampingFraction: 0.72), value: draft.isValid)
    }

    // MARK: - Sheet Background

    private var sheetBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(hex: "#EEF0FF"))
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.72))
            // Subtle top blossom glow for check-out
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(hex: "#FF8AC6").opacity(0.05), Color.clear],
                    startPoint: .top,
                    endPoint: .init(x: 0.5, y: 0.35)
                ))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.90), Color(hex: "#A898FF").opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: Color(hex: "#A898FF").opacity(0.18), radius: 32, x: 0, y: 16)
        .shadow(color: Color(hex: "#FF8AC6").opacity(0.08), radius: 8, x: 0, y: 3)
    }
}

// MARK: - CheckOutCollectorCard

private struct CheckOutCollectorCard: View {
    let collector: AuthorisedCollector
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                // Avatar circle
                ZStack {
                    Circle()
                        .fill(isSelected
                            ? LinearGradient(
                                colors: [Color.primaryTeal.opacity(0.24), Color(hex: "#6DD0FF").opacity(0.14)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                              )
                            : LinearGradient(
                                colors: [Color(hex: "#A898FF").opacity(0.12), Color(hex: "#A898FF").opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                              )
                        )
                        .frame(width: 44, height: 44)
                        .overlay(
                            Circle()
                                .stroke(
                                    isSelected ? Color.primaryTeal.opacity(0.50) : Color(hex: "#A898FF").opacity(0.20),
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
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: isSelected ? "#1A2050" : "#252A5A"))

                    Text(AttendanceRelationship(rawValue: collector.relationship)?.displayTitle ?? collector.relationship)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(hex: isSelected ? "#4AABB8" : "#8A94C8"))
                }

                Spacer()

                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.primaryTeal)
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Circle()
                        .strokeBorder(Color(hex: "#C8CAE0"), lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(isSelected
                                ? LinearGradient(
                                    colors: [Color.primaryTeal.opacity(0.12), Color(hex: "#6DD0FF").opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                  )
                                : LinearGradient(
                                    colors: [Color.white.opacity(0.72), Color.white.opacity(0.45)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                  )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(
                                isSelected
                                    ? LinearGradient(
                                        colors: [Color.primaryTeal.opacity(0.55), Color.primaryTeal.opacity(0.20)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                      )
                                    : LinearGradient(
                                        colors: [Color.white.opacity(0.88), Color(hex: "#A898FF").opacity(0.18)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                      ),
                                lineWidth: isSelected ? 1.4 : 1
                            )
                    )
            }
            .scaleEffect(isSelected ? 1.02 : 1)
            .shadow(
                color: isSelected ? Color.primaryTeal.opacity(0.20) : Color(hex: "#A898FF").opacity(0.08),
                radius: isSelected ? 14 : 4,
                x: 0, y: isSelected ? 7 : 2
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.32, dampingFraction: 0.70), value: isSelected)
    }
}
