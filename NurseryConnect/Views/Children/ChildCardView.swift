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
    static let cornerRadius: CGFloat       = 26
    static let contentPadding: CGFloat     = 14
    static let accentWidth: CGFloat        = 4

    static let avatarSize: CGFloat         = 54
    static let avatarFont: CGFloat         = 22
    static let avatarRingWidth: CGFloat    = 1

    static let tileSize: CGFloat           = 58
    static let tileInactiveOpacity: Double = 1.0

    static let nameFontSize: CGFloat       = 34
    static let nameScale: CGFloat          = 0.82
    static let metaFontSize: CGFloat       = 14

    static let topRowSpacing: CGFloat      = 12
    static let zoneSpacing: CGFloat        = 10
    static let badgeStackSpacing: CGFloat  = 4
    static let metaSpacing: CGFloat        = 4

    static let badgeHPadding: CGFloat      = 10
    static let badgeVPadding: CGFloat      = 6
    static let tileCornerRadius: CGFloat   = 16

    static let absentPanelCorner: CGFloat  = 26
    static let absentPanelHeight: CGFloat  = 86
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
    /// Surface color used by redesigned list cards
    static let cardSurface      = Color(hex: "#F2F1F8")
    /// Soft chip backdrop
    static let chipSurface      = Color(hex: "#ECEAF2")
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
        let pair: (Color, Color)
        if isPresent {
            pair = (Color(hex: "#5EFFC0"), Color(hex: "#52DFAF"))
        } else {
            pair = (Color(hex: "#FFD95E"), Color(hex: "#F0C94E"))
        }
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
            RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                .fill(Color.cardSurface)
        }
        .clipShape(RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                .strokeBorder(
                    Color(hex: "#E8E5F2"),
                    lineWidth: 1
                )
        }
        .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 1)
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
            GlowingAvatarView(name: profile.name, gradient: palette.gradient)

            VStack(alignment: .leading, spacing: ChildCardMetrics.metaSpacing) {
                // typography.on_glass_light.primary — #252A5A
                Text(profile.name)
                    .font(.system(size: ChildCardMetrics.nameFontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.cardInk)
                    .lineLimit(1)
                    .minimumScaleFactor(ChildCardMetrics.nameScale)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(profile.ageYears)y \(profile.ageMonths)m")
                        .font(.system(size: ChildCardMetrics.metaFontSize, weight: .medium))
                    Text("·")
                        .font(.system(size: ChildCardMetrics.metaFontSize, weight: .light))
                        .foregroundStyle(Color.cardMuted)
                    Image(systemName: "building.columns.fill")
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
                OutlineBadgePill(
                    icon: "exclamationmark.triangle.fill",
                    text: "Allergy",
                    tint: Color(hex: "#D74444"),
                    fill: Color(hex: "#FBEDEE")
                )
            }
            if profile.hasActiveIncident {
                OutlineBadgePill(
                    icon: "exclamationmark.shield.fill",
                    text: "Incident",
                    tint: Color(hex: "#A16A00"),
                    fill: Color(hex: "#FFF4DB")
                )
            }
            if !profile.hasPhotoConsent {
                OutlineBadgePill(
                    icon: SFSymbolCompat.noPhotoConsent,
                    text: "No Photo",
                    tint: Color(hex: "#717189"),
                    fill: Color(hex: "#EAE8F2")
                )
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
            HStack(spacing: 8) {
                ForEach(ActivityType.stripOrder, id: \.self) { type in
                    let act = profile.activities.first(where: { $0.type == type })
                        ?? DailyActivity(type: type, count: 0, isCompleted: false, lastLoggedAt: nil)
                    ActivityIconTile(activity: act)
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
        VStack(spacing: 6) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color(hex: "#6D6E80"))
            Text("Absent Today")
                .font(.system(size: 16, weight: .semibold))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .foregroundStyle(Color(hex: "#6D6E80"))
        }
        .frame(maxWidth: .infinity)
        .frame(height: ChildCardMetrics.absentPanelHeight)
        .background {
            RoundedRectangle(cornerRadius: ChildCardMetrics.absentPanelCorner, style: .continuous)
                .fill(Color(hex: "#ECEAF2"))
                .overlay {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.absentPanelCorner, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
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

    private var initials: String {
        let words = name
            .split(separator: " ")
            .prefix(2)
            .map { String($0.prefix(1)).uppercased() }
        let joined = words.joined()
        return joined.isEmpty ? "?" : joined
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.tokenBlossom, Color.tokenLavender],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.9), Color.white.opacity(0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: ChildCardMetrics.avatarRingWidth
                )
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            Text(initials)
                .font(.system(size: ChildCardMetrics.avatarFont, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - OutlineBadgePill (allergy / no-photo / incident)

private struct OutlineBadgePill: View {
    let icon: String
    let text: String
    let tint: Color
    let fill: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, ChildCardMetrics.badgeHPadding)
        .padding(.vertical, ChildCardMetrics.badgeVPadding)
        .background {
            Capsule()
                .fill(fill)
                .overlay {
                    Capsule()
                        .strokeBorder(tint.opacity(0.12), lineWidth: 1)
                }
        }
    }
}

// MARK: - ActivityIconTile

private struct ActivityIconTile: View {
    let activity: DailyActivity

    private var cfg: (icon: String, color: Color, label: String) { activity.type.cardVisual }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: ChildCardMetrics.tileCornerRadius, style: .continuous)
                .fill(activity.isCompleted ? activity.type.tileColor : Color.chipSurface)
                .overlay {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.tileCornerRadius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.6), lineWidth: 1)
                }
                .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)
                .opacity(activity.isCompleted ? 1 : ChildCardMetrics.tileInactiveOpacity)

            Image(systemName: cfg.icon)
                .foregroundStyle(activity.isCompleted ? .white : Color.cardMuted.opacity(0.9))
                .font(.system(size: 22, weight: .semibold))
                .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)

            if activity.count > 1 {
                Text("\(activity.count)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#7E6DF7"))
                    .frame(width: 25, height: 25)
                    .background(Color.white, in: Circle())
                    .overlay {
                        Circle().strokeBorder(Color(hex: "#E8E5F2"), lineWidth: 1)
                    }
                    .offset(x: 6, y: -6)
            }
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
