//
//  ChildCardView.swift
//  NurseryConnect
//
//  Purpose: Liquid Glass roster card — colour values from nurseryconnect-theme.tokens.json.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - Metrics

private enum ChildCardMetrics {
    static let cornerRadius: CGFloat       = 24   // glass.radius.lg
    static let contentPadding: CGFloat     = 16
    static let accentWidth: CGFloat        = 3.5

    static let avatarSize: CGFloat         = 52
    static let avatarFont: CGFloat         = 20
    static let avatarRingWidth: CGFloat    = 2
    static let avatarGlowBlur: CGFloat     = 10

    static let tileCorner: CGFloat         = 10
    static let tileInactiveOpacity: Double = 0.30

    static let nameFontSize: CGFloat       = 17
    static let metaFontSize: CGFloat       = 12.5

    static let topRowSpacing: CGFloat      = 11
    static let zoneSpacing: CGFloat        = 11
    static let badgeStackSpacing: CGFloat  = 4
    static let metaSpacing: CGFloat        = 3

    static let badgeHPadding: CGFloat      = 7
    static let badgeVPadding: CGFloat      = 4.5

    static let absentCardOpacity: Double   = 0.72
    static let absentSaturation: CGFloat   = 0.40
    static let absentStripCorner: CGFloat  = 10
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

    // ── Module accents ─────────────────────────────────────────
    /// modules.meals.accent.light
    static let tileMeal         = Color(hex: "#FFA06E")
    /// modules.sleep.accent.light
    static let tileSleep        = Color(hex: "#6DD0FF")
    /// modules.activities.accent.light
    static let tileActivity     = Color(hex: "#5EFFC0")
    /// modules.mood.accent.light
    static let tileWellbeing    = Color(hex: "#FFD740")
    /// modules.incidents.accent.light
    static let tileCoral        = Color(hex: "#FF8880")
    /// modules.diary.accent.light
    static let tileDiary        = Color(hex: "#B0BAFF")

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

// MARK: - Activity type → tile colour (token-driven)

private extension ActivityType {
    var tileColor: Color {
        switch self {
        case .meal:             return .tileMeal
        case .sleep:            return .tileSleep
        case .nappy:            return .tileCoral      // nappy → incidents coral family
        case .learningActivity: return .tileActivity
        case .wellbeing:        return .tileWellbeing
        case .notes:            return .tileDiary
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

// MARK: - ChildCardView

struct ChildCardView: View {
    let profile: ChildCardProfile

    private var pres: ChildCardPresentation { ChildCardPresentation(profile: profile) }
    private var palette: (gradient: LinearGradient, start: Color, end: Color) { profile.accentPalette }

    var body: some View {
        let p = pres
        HStack(alignment: .top, spacing: 0) {
            accentStrip
            mainColumn(p)
        }
        .background {
            ZStack {
                // material first (backdrop-blur), white tint on top for max card clarity
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)                                       // backdrop-blur 24px
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(profile.isPresent ? 0.88 : 0.55))    // raised: crisper glass
                if profile.hasAllergy {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                        .fill(Color.alertCoral.opacity(0.06))                      // modules.incidents.background.light ≈ 0.12 halved
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous))
        .overlay {
            // glass.border.light.standard — 1px; raised opacities for crisper premium edge
            RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(1.0),    // top highlight — full brightness
                            Color.white.opacity(0.50)    // bottom — lifted from 0.30
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        // semantic.shadow.card.light — 0 8px 32px rgba(168,152,255,0.18), 0 2px 8px rgba(168,152,255,0.10)
        .shadow(color: Color.tokenLavender.opacity(0.18), radius: 16, x: 0, y: 8)
        .shadow(color: Color.tokenLavender.opacity(0.10), radius: 4,  x: 0, y: 2)
        // Absent: muted + desaturated
        .opacity(profile.isPresent ? 1.0 : ChildCardMetrics.absentCardOpacity)
        .saturation(profile.isPresent ? 1.0 : ChildCardMetrics.absentSaturation)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(p.a11ySummary)
    }

    // MARK: Left accent strip (per-child palette gradient)

    private var accentStrip: some View {
        palette.gradient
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
            GlowingAvatarView(name: profile.name, gradient: palette.gradient, glowColor: palette.start)

            VStack(alignment: .leading, spacing: ChildCardMetrics.metaSpacing) {
                // typography.on_glass_light.primary — #252A5A
                Text(profile.name)
                    .font(.system(size: ChildCardMetrics.nameFontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.cardInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.88)

                // typography.on_glass_light.secondary — #6B74A8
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
                // modules.incidents.accent.light — #FF8880
                SolidBadgePill(icon: "exclamationmark.triangle.fill", text: "Allergy",
                               fill: Color(hex: "#FF8880"))
            }
            if profile.hasActiveIncident {
                // butter.300 — #FFD740
                SolidBadgePill(icon: "exclamationmark.shield.fill", text: "Incident",
                               fill: Color(hex: "#FFD740"))
            }
            if !profile.hasPhotoConsent {
                // neutral.700 — #252A5A
                SolidBadgePill(icon: SFSymbolCompat.noPhotoConsent, text: "No Photo",
                               fill: Color(hex: "#252A5A"))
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
            HStack(spacing: 4) {
                ForEach(ActivityType.stripOrder, id: \.self) { type in
                    let act = profile.activities.first(where: { $0.type == type })
                        ?? DailyActivity(type: type, count: 0, isCompleted: false, lastLoggedAt: nil)
                    ActivityIconTile(activity: act)
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            activityFooter(p)
        }
    }

    // MARK: Activity footer

    @ViewBuilder
    private func activityFooter(_ p: ChildCardPresentation) -> some View {
        if let last = p.lastCareActivity, let ts = last.lastLoggedAt {
            let cfg = last.type.cardVisual
            HStack(spacing: 5) {
                Image(systemName: cfg.icon)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(last.type.tileColor)
                Text("Last: \(cfg.label) · \(relativeTimeString(from: ts))")
                    .font(.caption2.weight(.medium))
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

// MARK: - GlowingAvatarView

private struct GlowingAvatarView: View {
    let name: String
    let gradient: LinearGradient
    let glowColor: Color

    private var initial: String {
        String(name.trimmingCharacters(in: .whitespaces).first ?? "?").uppercased()
    }

    var body: some View {
        ZStack {
            // Glow halo using brand.gradient / module accent
            Circle()
                .fill(glowColor.opacity(0.35))
                .frame(width: ChildCardMetrics.avatarSize + 12,
                       height: ChildCardMetrics.avatarSize + 12)
                .blur(radius: ChildCardMetrics.avatarGlowBlur)

            // Avatar circle — brand gradient (blossom → lavender → sky)
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.tokenBlossom, Color.tokenLavender],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            // glass.border.light.inner — rgba(255,255,255,0.90) shimmer ring
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.90), Color.white.opacity(0.20)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: ChildCardMetrics.avatarRingWidth
                )
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            // typography.on_gradient.primary — #FFFFFF
            Text(initial)
                .font(.system(size: ChildCardMetrics.avatarFont, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.20), radius: 2, y: 1)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - SolidBadgePill (allergy / no-photo / incident)

/// Solid-fill badge — text always white. Token fill colours passed at call site.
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

// MARK: - ActivityIconTile

private struct ActivityIconTile: View {
    let activity: DailyActivity

    private var cfg: (icon: String, color: Color, label: String) { activity.type.cardVisual }

    var body: some View {
        GeometryReader { geo in
            let side       = min(geo.size.width, geo.size.height)
            let corner     = max(8, min(side * 0.28, ChildCardMetrics.tileCorner + 6))
            let iconSize   = max(11, side * 0.38)
            let badgeFont  = max(7,  side * 0.20)
            let badgePad   = max(2,  side * 0.07)
            let badgeOff   = side * 0.11

            ZStack(alignment: .topTrailing) {
                if activity.isCompleted {
                    // Vivid solid fill — module accent token colour
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(activity.type.tileColor)
                        .frame(width: side, height: side)
                } else {
                    // glass.tint.light.chip — rgba(255,255,255,0.50) at 30 % opacity
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(Color.white.opacity(0.50))
                        .overlay {
                            RoundedRectangle(cornerRadius: corner, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
                        }
                        .frame(width: side, height: side)
                        .opacity(ChildCardMetrics.tileInactiveOpacity)
                }

                // Icon — white on active; muted (neutral.400) on ghost
                Image(systemName: cfg.icon)
                    .foregroundStyle(activity.isCompleted ? .white : Color.cardMuted)
                    .font(.system(size: iconSize, weight: .bold))
                    .frame(width: side, height: side)

                // Count badge — white circle, lavender.400 (#8B6EFF) number text
                if activity.count > 1 {
                    Text("\(activity.count)")
                        .font(.system(size: badgeFont, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "#8B6EFF"))   // lavender.400
                        .padding(badgePad)
                        .background(Color.white, in: Circle())
                        .shadow(color: Color.black.opacity(0.10), radius: 3, y: 1)
                        .offset(x: badgeOff, y: -badgeOff)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .accessibilityLabel("\(cfg.label), \(activity.isCompleted ? "logged" : "not logged"), count \(activity.count)")
    }
}

// MARK: - Preview

private struct ChildCardPreviewHost: View {
    var body: some View {
        ZStack {
            // semantic.background.canvas.light — #EEF0FF
            Color(hex: "#EEF0FF").ignoresSafeArea()

            // Ambient orbs — token brand colours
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
        let nappy = DailyActivity(type: .nappy,            count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-7200))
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
