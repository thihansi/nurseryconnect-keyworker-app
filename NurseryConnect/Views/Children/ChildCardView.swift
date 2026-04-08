//
//  ChildCardView.swift
//  NurseryConnect
//
//  Purpose: Liquid Glass roster card — colour values from nurseryconnect-theme.tokens.json.
//  Created by Thihansi Gunawardena on 2026-04-09.
//  Redesigned: Floating Glass v2 — gradient avatar ring, pastel pill icon tiles,
//              pill badges, room-tinted card background, enlarged activity footer dot.
//

import SwiftUI

// MARK: - Metrics

private enum ChildCardMetrics {
    static let cornerRadius: CGFloat       = 20   // slightly larger for "lifted" feel (was 24, bumped per design)
    static let contentPadding: CGFloat     = 16
    static let accentWidth: CGFloat        = 4

    static let avatarSize: CGFloat         = 52
    static let avatarFont: CGFloat         = 20
    static let avatarRingWidth: CGFloat    = 2.5  // gradient ring around avatar

    static let tileSize: CGFloat           = 44   // explicit pill tile target (~44×44pt)
    static let tileCorner: CGFloat         = 11
    static let tileInactiveOpacity: Double = 0.28
    static let tileLabelSize: CGFloat      = 8.5

    static let nameFontSize: CGFloat       = 17
    static let metaFontSize: CGFloat       = 12.5

    static let topRowSpacing: CGFloat      = 11
    static let zoneSpacing: CGFloat        = 12
    static let badgeStackSpacing: CGFloat  = 5
    static let metaSpacing: CGFloat        = 3

    static let badgeHPadding: CGFloat      = 8
    static let badgeVPadding: CGFloat      = 5

    static let absentCardOpacity: Double   = 0.72
    static let absentSaturation: CGFloat   = 0.35
    static let absentStripCorner: CGFloat  = 10

    static let footerDotSize: CGFloat      = 7    // slightly larger colored dot in footer
    static let dividerOpacity: Double      = 0.12
}

// MARK: - Token colours (mapped 1:1 from nurseryconnect-theme.tokens.json)

private extension Color {
    // ── Brand ──────────────────────────────────────────────────
    /// brand.gradient.start  (blossom 300)
    static let tokenBlossom     = Color(hex: "#FF8AC6")
    /// brand.primary.default (lavender 300)
    static let tokenLavender    = Color(hex: "#A898FF")
    /// brand.gradient.end    (sky 300)
    static let tokenSky         = Color(hex: "#6DD0FF")

    // ── Module accents (redesigned palette per spec) ────────────
    /// Meals — Warm Peach #FFB347
    static let tileMeal         = Color(hex: "#FFB347")
    /// Sleep — Soft Indigo #7B8FD4
    static let tileSleep        = Color(hex: "#7B8FD4")
    /// Care/Diaper — Sky Teal #5CC8C8
    static let tileCare         = Color(hex: "#5CC8C8")
    /// Activity — Coral Rose #FF7F7F
    static let tileActivity     = Color(hex: "#FF7F7F")
    /// Mood — Sunny Yellow #FFD166
    static let tileWellbeing    = Color(hex: "#FFD166")
    /// Notes — Lavender #A89BD4
    static let tileDiary        = Color(hex: "#A89BD4")

    // ── Neutral / text ─────────────────────────────────────────
    /// neutral.700 — deep ink, primary text on glass
    static let cardInk          = Color(hex: "#252A5A")
    /// neutral.500 — secondary text
    static let cardSecondary    = Color(hex: "#6B74A8")
    /// neutral.400 — muted / placeholders
    static let cardMuted        = Color(hex: "#9BA3C8")
    /// coral.300 — alert / allergy
    static let alertCoral       = Color(hex: "#FF8880")
}

// MARK: - Activity type → tile colour (redesigned per spec)

private extension ActivityType {
    var tileColor: Color {
        switch self {
        case .meal:             return .tileMeal
        case .sleep:            return .tileSleep
        case .nappy:            return .tileCare
        case .learningActivity: return .tileActivity
        case .wellbeing:        return .tileWellbeing
        case .notes:            return .tileDiary
        }
    }

    /// SF Symbol to use in the redesigned tile (per spec mapping)
    var tileSymbol: String {
        switch self {
        case .meal:             return "fork.knife"
        case .sleep:            return "moon.zzz.fill"
        case .nappy:            return "drop.fill"
        case .learningActivity: return "figure.play"
        case .wellbeing:        return "face.smiling.fill"
        case .notes:            return "pencil.and.list.clipboard"
        }
    }

    /// Short label underneath each tile
    var tileLabel: String {
        switch self {
        case .meal:             return "Meals"
        case .sleep:            return "Sleep"
        case .nappy:            return "Care"
        case .learningActivity: return "Activity"
        case .wellbeing:        return "Mood"
        case .notes:            return "Notes"
        }
    }
}

// MARK: - Room → subtle card gradient tint

private extension String {
    /// Returns a very subtle room-keyed gradient tint (15 % opacity) for the card background.
    var roomCardTint: Color {
        switch self.lowercased() {
        case let s where s.contains("teddy"):  return Color(hex: "#C9BFFF") // warm lavender
        case let s where s.contains("panda"):  return Color(hex: "#93FFCF") // soft mint
        case let s where s.contains("bunny"):  return Color(hex: "#A2E2FF") // soft sky
        case let s where s.contains("lion"):   return Color(hex: "#FFC499") // warm peach
        case let s where s.contains("tiger"):  return Color(hex: "#FFB3DC") // blossom
        default:                               return Color(hex: "#C9BFFF") // lavender fallback
        }
    }
}

// MARK: - Per-child accent (deterministic from UUID hash, all token colours)

private extension ChildCardProfile {
    var accentPalette: (gradient: LinearGradient, start: Color, end: Color) {
        // All stops pull from global.palette tokens
        let palettes: [(Color, Color)] = [
            (Color(hex: "#C9BFFF"), Color(hex: "#A898FF")),  // lavender 200 → 300
            (Color(hex: "#FFB3DC"), Color(hex: "#FF8AC6")),  // blossom 200 → 300
            (Color(hex: "#A2E2FF"), Color(hex: "#6DD0FF")),  // sky 200 → 300
            (Color(hex: "#93FFCF"), Color(hex: "#5EFFC0")),  // mint 200 → 300
            (Color(hex: "#FFC499"), Color(hex: "#FFA06E")),  // peach 200 → 300
        ]
        let pair = palettes[abs(id.hashValue) % palettes.count]
        return (
            gradient: LinearGradient(colors: [pair.0, pair.1], startPoint: .top, endPoint: .bottom),
            start: pair.0,
            end: pair.1
        )
    }
}

// MARK: - Presentation

private struct ChildCardPresentation {
    let profile: ChildCardProfile

    var completedCount: Int { profile.activities.filter(\.isCompleted).count }

    var lastCareActivity: DailyActivity? {
        profile.activities
            .compactMap { a -> (DailyActivity, Date)? in
                guard a.isCompleted, let t = a.lastLoggedAt else { return nil }
                return (a, t)
            }
            .max(by: { $0.1 < $1.1 })?.0
    }

    var a11ySummary: String {
        let allergy  = profile.hasAllergy ? ", allergy recorded" : ""
        let photo    = profile.hasPhotoConsent ? "" : ", photography consent not given"
        let incident = profile.hasActiveIncident ? ", open incident" : ""
        let hint     = completedCount > 0 ? ", \(completedCount) care activities logged today" : ", no care activities logged today"
        return "\(profile.name), \(profile.ageYears)y \(profile.ageMonths)m, \(profile.isPresent ? "present" : "absent")\(hint)\(allergy)\(photo)\(incident)"
    }
}

// MARK: - Status accent strip color

private extension ChildCardProfile {
    /// Left-edge accent strip color: green = checked in, grey = absent, red = has allergy
    var statusStripColor: Color {
        if hasAllergy { return Color(hex: "#FF8880") }         // allergy alert — coral
        if isPresent  { return Color(hex: "#5CC8C8") }         // checked in — teal green
        return Color(hex: "#C8CCE8")                           // absent — muted grey
    }
    var statusStripGradient: LinearGradient {
        if hasAllergy {
            return LinearGradient(
                colors: [Color(hex: "#FF8880"), Color(hex: "#FFB0AC")],
                startPoint: .top, endPoint: .bottom
            )
        }
        if isPresent {
            return LinearGradient(
                colors: [Color(hex: "#5CC8C8"), Color(hex: "#93FFCF")],
                startPoint: .top, endPoint: .bottom
            )
        }
        return LinearGradient(
            colors: [Color(hex: "#C8CCE8"), Color(hex: "#E0E4FF")],
            startPoint: .top, endPoint: .bottom
        )
    }
}

// MARK: - ChildCardView

struct ChildCardView: View {
    let profile: ChildCardProfile

    private var pres: ChildCardPresentation { ChildCardPresentation(profile: profile) }
    private var palette: (gradient: LinearGradient, start: Color, end: Color) { profile.accentPalette }

    var body: some View {
        let p = pres
        HStack(alignment: .top, spacing: 0) {
            statusAccentStrip
            mainColumn(p)
        }
        .background {
            ZStack {
                // Frosted glass base
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                // White glass tint
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(profile.isPresent ? 0.62 : 0.40))
                // Room-keyed subtle gradient tint (15% opacity)
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                profile.roomName.roomCardTint.opacity(0.15),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                // Allergy tint overlay
                if profile.hasAllergy {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                        .fill(Color.alertCoral.opacity(0.05))
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous))
        .overlay {
            // Gradient glass border — top highlight fades to subtle bottom
            RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.85),
                            Color.white.opacity(0.25)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        // Lifted-off-page shadow: lower opacity + larger blur radius
        .shadow(color: Color.tokenLavender.opacity(0.16), radius: 22, x: 0, y: 10)
        .shadow(color: Color.tokenLavender.opacity(0.08), radius: 5,  x: 0, y: 2)
        // Absent: muted + desaturated
        .opacity(profile.isPresent ? 1.0 : ChildCardMetrics.absentCardOpacity)
        .saturation(profile.isPresent ? 1.0 : ChildCardMetrics.absentSaturation)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(p.a11ySummary)
    }

    // MARK: Status accent strip (green = in, grey = absent, red = allergy)

    private var statusAccentStrip: some View {
        profile.statusStripGradient
            .frame(width: ChildCardMetrics.accentWidth)
            .frame(maxHeight: .infinity)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: ChildCardMetrics.cornerRadius,
                    bottomLeadingRadius: ChildCardMetrics.cornerRadius,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 0
                )
            )
    }

    // MARK: Main content column

    private func mainColumn(_ p: ChildCardPresentation) -> some View {
        VStack(alignment: .leading, spacing: ChildCardMetrics.zoneSpacing) {
            topRow
            activityZone(p)
        }
        .padding(ChildCardMetrics.contentPadding)
    }

    // MARK: Top row

    private var topRow: some View {
        HStack(alignment: .top, spacing: ChildCardMetrics.topRowSpacing) {
            // Avatar with gradient ring (room palette colours)
            GradientRingAvatarView(
                name: profile.name,
                ringGradient: palette.gradient,
                fillGradient: LinearGradient(
                    colors: [Color.tokenBlossom, Color.tokenLavender],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            VStack(alignment: .leading, spacing: ChildCardMetrics.metaSpacing) {
                Text(profile.name)
                    .font(.system(size: ChildCardMetrics.nameFontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.cardInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.88)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(profile.ageYears)y \(profile.ageMonths)m")
                        .font(.system(size: ChildCardMetrics.metaFontSize, weight: .medium))
                    Text("·")
                        .font(.system(size: ChildCardMetrics.metaFontSize, weight: .light))
                        .foregroundStyle(Color.cardMuted)
                    Image(systemName: "building.2")
                        .font(.system(size: ChildCardMetrics.metaFontSize - 1, weight: .semibold))
                    Text(profile.roomName)
                        .font(.system(size: ChildCardMetrics.metaFontSize, weight: .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }
                .foregroundStyle(Color.cardSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            badgeColumn
        }
    }

    // MARK: Badge column

    private var badgeColumn: some View {
        VStack(alignment: .trailing, spacing: ChildCardMetrics.badgeStackSpacing) {
            if profile.hasAllergy {
                // Allergy: pill with soft red gradient, slightly larger, clear text
                AllergyBadge()
            }
            if profile.hasActiveIncident {
                SolidBadgePill(icon: "exclamationmark.shield.fill", text: "Incident",
                               fill: Color(hex: "#FFD740"))
            }
            if !profile.hasPhotoConsent {
                // No Photo: subtle grey pill, camera-slash, lower visual weight
                NoPhotoBadge()
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    // MARK: Activity zone

    @ViewBuilder
    private func activityZone(_ p: ChildCardPresentation) -> some View {
        if profile.isPresent {
            presentActivityStrip(p)
        } else {
            absentStrip
        }
    }

    // MARK: Present activity strip

    private func presentActivityStrip(_ p: ChildCardPresentation) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 5) {
                ForEach(ActivityType.stripOrder, id: \.self) { type in
                    let act = profile.activities.first(where: { $0.type == type })
                        ?? DailyActivity(type: type, count: 0, isCompleted: false, lastLoggedAt: nil)
                    PastelPillTile(activity: act)
                        .frame(maxWidth: .infinity)
                }
            }
            activityFooter(p)
        }
    }

    // MARK: Activity footer

    @ViewBuilder
    private func activityFooter(_ p: ChildCardPresentation) -> some View {
        // Thin divider above footer
        Rectangle()
            .fill(Color.cardMuted.opacity(ChildCardMetrics.dividerOpacity))
            .frame(height: 1)

        if let last = p.lastCareActivity, let ts = last.lastLoggedAt {
            let cfg = last.type.cardVisual
            HStack(spacing: 6) {
                // Colored dot — slightly larger, matches activity type
                Circle()
                    .fill(last.type.tileColor)
                    .frame(width: ChildCardMetrics.footerDotSize, height: ChildCardMetrics.footerDotSize)
                    .shadow(color: last.type.tileColor.opacity(0.45), radius: 3)

                Text("Last: \(cfg.label) · \(relativeTimeString(from: ts))")
                    .font(.caption2.weight(.semibold))           // slightly bolder
                    .foregroundStyle(Color.cardSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Text("No care entries logged yet today")
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.cardMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Absent strip

    private var absentStrip: some View {
        HStack(spacing: 7) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.cardMuted)
            Text("Absent Today")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.cardMuted)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background {
            RoundedRectangle(cornerRadius: ChildCardMetrics.absentStripCorner, style: .continuous)
                .fill(Color.cardMuted.opacity(0.08))
                .overlay {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.absentStripCorner, style: .continuous)
                        .strokeBorder(Color.cardMuted.opacity(0.18), lineWidth: 1)
                }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - ChildCardPressStyle

struct ChildCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.988 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
            .overlay {
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(configuration.isPressed ? 0.62 : 0),
                                Color.white.opacity(configuration.isPressed ? 0.12 : 0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: configuration.isPressed ? 1.25 : 0
                    )
                    .allowsHitTesting(false)
            }
    }
}

// MARK: - GradientRingAvatarView

/// Avatar with a 2pt gradient ring using the room's accent palette + pastel gradient fill.
private struct GradientRingAvatarView: View {
    let name: String
    let ringGradient: LinearGradient
    let fillGradient: LinearGradient

    private var initial: String {
        String(name.trimmingCharacters(in: .whitespaces).first ?? "?").uppercased()
    }

    var body: some View {
        ZStack {
            // Gradient ring (2pt, room colour palette)
            Circle()
                .stroke(ringGradient, lineWidth: ChildCardMetrics.avatarRingWidth)
                .frame(
                    width: ChildCardMetrics.avatarSize + ChildCardMetrics.avatarRingWidth * 2 + 2,
                    height: ChildCardMetrics.avatarSize + ChildCardMetrics.avatarRingWidth * 2 + 2
                )

            // Avatar fill — pastel gradient (blossom → lavender)
            Circle()
                .fill(fillGradient)
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            // Inner shimmer
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.75), Color.white.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            // Initial text
            Text(initial)
                .font(.system(size: ChildCardMetrics.avatarFont, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.18), radius: 2, y: 1)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - AllergyBadge

/// Pill with soft red gradient — slightly larger so it reads clearly.
private struct AllergyBadge: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 9, weight: .bold))
            Text("Allergy")
                .font(.system(size: 10, weight: .bold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, ChildCardMetrics.badgeHPadding + 1)
        .padding(.vertical, ChildCardMetrics.badgeVPadding)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#FF8880"), Color(hex: "#FF6057")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: Color(hex: "#FF8880").opacity(0.35), radius: 6, y: 2)
    }
}

// MARK: - NoPhotoBadge

/// Grey pill with camera-slash — lower visual weight, doesn't compete with allergy badge.
private struct NoPhotoBadge: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: SFSymbolCompat.noPhotoConsent)
                .font(.system(size: 8.5, weight: .semibold))
            Text("No Photo")
                .font(.system(size: 9.5, weight: .semibold))
        }
        .foregroundStyle(Color(hex: "#6B74A8").opacity(0.80))
        .padding(.horizontal, ChildCardMetrics.badgeHPadding)
        .padding(.vertical, ChildCardMetrics.badgeVPadding - 0.5)
        .background(
            Capsule()
                .fill(Color(hex: "#E0E4FF").opacity(0.70))
                .overlay(
                    Capsule()
                        .strokeBorder(Color(hex: "#C8CCE8").opacity(0.60), lineWidth: 1)
                )
        )
    }
}

// MARK: - SolidBadgePill (incident only, kept for backward compat)

private struct SolidBadgePill: View {
    let icon: String
    let text: String
    let fill: Color

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 8.5, weight: .bold))
            Text(text)
                .font(.system(size: 9.5, weight: .bold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, ChildCardMetrics.badgeHPadding)
        .padding(.vertical, ChildCardMetrics.badgeVPadding)
        .background(fill, in: Capsule())
        .shadow(color: fill.opacity(0.30), radius: 5, y: 2)
    }
}

// MARK: - PastelPillTile

/// Redesigned activity tile: rounded square ~44×44pt, pastel tint background (15 % opacity),
/// full-colour icon, small label underneath, badge on top-right.
private struct PastelPillTile: View {
    let activity: DailyActivity

    private var color: Color  { activity.type.tileColor }
    private var symbol: String { activity.type.tileSymbol }
    private var label: String  { activity.type.tileLabel }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 3) {
                ZStack {
                    if activity.isCompleted {
                        // Active: rounded square, tint bg at 15%, icon at full colour
                        RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                            .fill(color.opacity(0.15))
                            .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)
                            .overlay(
                                RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                                    .strokeBorder(color.opacity(0.30), lineWidth: 1)
                            )
                        Image(systemName: symbol)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(color)
                    } else {
                        // Inactive ghost: very low opacity
                        RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                            .fill(Color.white.opacity(0.40))
                            .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)
                            .overlay(
                                RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                                    .strokeBorder(Color.cardMuted.opacity(0.20), lineWidth: 1)
                            )
                            .opacity(ChildCardMetrics.tileInactiveOpacity)
                        Image(systemName: symbol)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.cardMuted.opacity(0.55))
                            .opacity(ChildCardMetrics.tileInactiveOpacity + 0.15)
                    }
                }
                .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)

                // Label underneath
                Text(label)
                    .font(.system(size: ChildCardMetrics.tileLabelSize, weight: .medium, design: .rounded))
                    .foregroundStyle(activity.isCompleted ? color : Color.cardMuted.opacity(0.55))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            // Count badge top-right on the square (only count > 1)
            if activity.count > 1 {
                Text("\(activity.count)")
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#8B6EFF"))
                    .padding(2.5)
                    .background(Color.white, in: Circle())
                    .shadow(color: Color.black.opacity(0.10), radius: 3, y: 1)
                    .offset(x: 4, y: -2)
            }
        }
        .accessibilityLabel("\(label), \(activity.isCompleted ? "logged" : "not logged"), count \(activity.count)")
    }
}

// MARK: - Preview

private struct ChildCardPreviewHost: View {
    var body: some View {
        ZStack {
            Color(hex: "#EEF0FF").ignoresSafeArea()

            Circle().fill(Color(hex: "#FF8AC6").opacity(0.45)).frame(width: 500).blur(radius: 80).offset(x: -100, y: -220)
            Circle().fill(Color(hex: "#A898FF").opacity(0.40)).frame(width: 600).blur(radius: 80).offset(x: 150, y: 200)
            Circle().fill(Color(hex: "#6DD0FF").opacity(0.35)).frame(width: 450).blur(radius: 80).offset(x: 120, y: -300)
            Circle().fill(Color(hex: "#5EFFC0").opacity(0.30)).frame(width: 300).blur(radius: 80).offset(x: 160, y: 400)

            ScrollView {
                VStack(spacing: 14) {
                    ChildCardView(profile: .previewChenuli)
                    ChildCardView(profile: .previewDinara)
                    ChildCardView(profile: .previewSuhansi)
                }
                .padding(20)
            }
        }
    }
}

#Preview("Light") { ChildCardPreviewHost().preferredColorScheme(.light) }
#Preview("Dark")  { ChildCardPreviewHost().preferredColorScheme(.dark) }

// MARK: - Preview data

private extension ChildCardProfile {
    static var previewChenuli: ChildCardProfile {
        let meal  = DailyActivity(type: .meal,             count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-4 * 3600))
        let sleep = DailyActivity(type: .sleep,            count: 2, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-36 * 60))
        let nappy = DailyActivity(type: .nappy,            count: 3, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-7200))
        let learn = DailyActivity(type: .learningActivity, count: 0, isCompleted: false, lastLoggedAt: nil)
        let wb    = DailyActivity(type: .wellbeing,        count: 0, isCompleted: false, lastLoggedAt: nil)
        let notes = DailyActivity(type: .notes,            count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(id: UUID(), name: "Chenuli", ageYears: 4, ageMonths: 1,
                                roomName: "Teddy Bear Room", avatarColor: Color(hex: "#C9BFFF"),
                                isPresent: true, hasAllergy: true, hasPhotoConsent: true,
                                hasActiveIncident: false, activities: [meal, sleep, nappy, learn, wb, notes])
    }

    static var previewDinara: ChildCardProfile {
        let meal  = DailyActivity(type: .meal,             count: 0, isCompleted: false, lastLoggedAt: nil)
        let sleep = DailyActivity(type: .sleep,            count: 0, isCompleted: false, lastLoggedAt: nil)
        let nappy = DailyActivity(type: .nappy,            count: 0, isCompleted: false, lastLoggedAt: nil)
        let learn = DailyActivity(type: .learningActivity, count: 0, isCompleted: false, lastLoggedAt: nil)
        let wb    = DailyActivity(type: .wellbeing,        count: 1, isCompleted: true,  lastLoggedAt: Date())
        let notes = DailyActivity(type: .notes,            count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(id: UUID(), name: "Dinara", ageYears: 4, ageMonths: 2,
                                roomName: "Panda Room", avatarColor: Color(hex: "#FFB3DC"),
                                isPresent: true, hasAllergy: true, hasPhotoConsent: false,
                                hasActiveIncident: false, activities: [meal, sleep, nappy, learn, wb, notes])
    }

    static var previewSuhansi: ChildCardProfile {
        let meal  = DailyActivity(type: .meal,             count: 0, isCompleted: false, lastLoggedAt: nil)
        let sleep = DailyActivity(type: .sleep,            count: 1, isCompleted: true,  lastLoggedAt: Date())
        let nappy = DailyActivity(type: .nappy,            count: 0, isCompleted: false, lastLoggedAt: nil)
        let learn = DailyActivity(type: .learningActivity, count: 0, isCompleted: false, lastLoggedAt: nil)
        let wb    = DailyActivity(type: .wellbeing,        count: 0, isCompleted: false, lastLoggedAt: nil)
        let notes = DailyActivity(type: .notes,            count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(id: UUID(), name: "Suhansi", ageYears: 4, ageMonths: 7,
                                roomName: "Bunny Room", avatarColor: Color(hex: "#A2E2FF"),
                                isPresent: false, hasAllergy: true, hasPhotoConsent: true,
                                hasActiveIncident: false, activities: [meal, sleep, nappy, learn, wb, notes])
    }

    init(
        id: UUID, name: String, ageYears: Int, ageMonths: Int, roomName: String,
        avatarColor: Color, isPresent: Bool, hasAllergy: Bool, hasPhotoConsent: Bool,
        hasActiveIncident: Bool, activities: [DailyActivity]
    ) {
        self.id = id; self.name = name; self.ageYears = ageYears; self.ageMonths = ageMonths
        self.roomName = roomName; self.avatarColor = avatarColor; self.isPresent = isPresent
        self.hasAllergy = hasAllergy; self.hasPhotoConsent = hasPhotoConsent
        self.hasActiveIncident = hasActiveIncident; self.activities = activities
    }
}
