//
//  ChildCardView.swift
//  NurseryConnect
//
//  Purpose: Liquid Glass–style roster card — material + tint on iOS 17+ (glassEffect when available).
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - Metrics

private enum ChildCardMetrics {
    // Card chrome
    static let cornerRadius: CGFloat = 22
    static let contentPadding: CGFloat = 16
    static let accentWidth: CGFloat = 4

    // Avatar
    static let avatarSize: CGFloat = 56
    static let avatarFont: CGFloat = 22
    static let avatarRingWidth: CGFloat = 2.5
    static let avatarGlowBlur: CGFloat = 10

    // Activity tile strip
    static let tileSize: CGFloat = 48
    static let tileCorner: CGFloat = 12
    static let tileIconSize: CGFloat = 17
    static let tileSpacing: CGFloat = 7
    static let tileInactiveOpacity: Double = 0.32

    // Count badge
    static let countBadgePadding: CGFloat = 3.5
    static let countBadgeOffset: CGFloat = 5

    // Typography
    static let nameFontSize: CGFloat = 18
    static let metaFontSize: CGFloat = 13

    // Spacing
    static let topRowSpacing: CGFloat = 12
    static let zoneSpacing: CGFloat = 12
    static let badgeStackSpacing: CGFloat = 4
    static let metaSpacing: CGFloat = 4

    // Badge
    static let badgeHPadding: CGFloat = 7
    static let badgeVPadding: CGFloat = 5

    // Progress bar
    static let progressBarHeight: CGFloat = 4

    // Absent
    static let absentCardOpacity: Double = 0.70
    static let absentSaturation: CGFloat = 0.18
    static let absentOverlayCorner: CGFloat = 14

    // Shadow
    static let shadowRadius: CGFloat = 28
    static let shadowOpacity: Double = 0.07
    static let shadowY: CGFloat = 8
}

// MARK: - Per-child accent palette (deterministic by UUID hash)

private extension ChildCardProfile {
    var accentPalette: (gradient: LinearGradient, start: Color, end: Color) {
        let palettes: [(Color, Color)] = [
            (Color(hex: "#C9B8F0"), Color(hex: "#9B79E8")),  // lavender
            (Color(hex: "#FAD9C1"), Color(hex: "#F59E6A")),  // peach
            (Color(hex: "#B8EAE0"), Color(hex: "#5BBDAA")),  // mint
            (Color(hex: "#F4C6D0"), Color(hex: "#E88BA0")),  // rose
            (Color(hex: "#A8D8FF"), Color(hex: "#5B9FD4")),  // sky
        ]
        let pair = palettes[abs(id.hashValue) % palettes.count]
        return (
            gradient: LinearGradient(colors: [pair.0, pair.1], startPoint: .top, endPoint: .bottom),
            start: pair.0,
            end: pair.1
        )
    }
}

// MARK: - Presentation (derived, kept out of body)

private struct ChildCardPresentation {
    let profile: ChildCardProfile

    var completedCount: Int {
        profile.activities.filter(\.isCompleted).count
    }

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
        return "\(profile.name), \(profile.ageYears)y \(profile.ageMonths)m, \(profile.isPresent ? "present" : "absent"), \(completedCount) of 6 activities logged\(allergy)\(photo)\(incident)"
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
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .fill(palette.start.opacity(0.06))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.white.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: palette.start.opacity(0.18), radius: ChildCardMetrics.shadowRadius, x: 0, y: ChildCardMetrics.shadowY)
        .shadow(color: Color.black.opacity(ChildCardMetrics.shadowOpacity), radius: 12, x: 0, y: 3)
        .opacity(profile.isPresent ? 1.0 : ChildCardMetrics.absentCardOpacity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(p.a11ySummary)
    }

    // MARK: Left accent strip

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
            GlowingAvatarView(
                name: profile.name,
                gradient: palette.gradient,
                glowColor: palette.start
            )

            VStack(alignment: .leading, spacing: ChildCardMetrics.metaSpacing) {
                Text(profile.name)
                    .font(.system(size: ChildCardMetrics.nameFontSize, weight: .bold))
                    .foregroundStyle(Color(hex: "#1A1A2E"))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .firstTextBaseline, spacing: ChildCardMetrics.metaSpacing) {
                    Text("\(profile.ageYears)y \(profile.ageMonths)m")
                    Image(systemName: "building.2")
                        .font(.caption.weight(.semibold))
                    Text(profile.roomName)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }
                .font(.system(size: ChildCardMetrics.metaFontSize))
                .foregroundStyle(Color(hex: "#6B6B8A"))
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            badgeColumn
        }
    }

    // MARK: Badge column

    private var badgeColumn: some View {
        VStack(alignment: .trailing, spacing: ChildCardMetrics.badgeStackSpacing) {
            if profile.hasAllergy {
                PremiumBadgePill(icon: "exclamationmark.triangle.fill", text: "Allergy",
                                 tint: Color(hex: "#FF4C4C"), glows: true)
            }
            if profile.hasActiveIncident {
                PremiumBadgePill(icon: "exclamationmark.shield.fill", text: "Incident",
                                 tint: Color(hex: "#F59E0B"), glows: false)
            }
            if !profile.hasPhotoConsent {
                PremiumBadgePill(icon: SFSymbolCompat.noPhotoConsent, text: "No Photo",
                                 tint: Color(hex: "#F59E0B"), glows: false)
            }
            if !profile.isPresent {
                PremiumBadgePill(icon: "moon.zzz.fill", text: "Absent Today",
                                 tint: Color(hex: "#8B8BA8"), glows: false)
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
            absentPlaceholder
        }
    }

    // MARK: Present activity strip

    private func presentActivityStrip(_ p: ChildCardPresentation) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // 6 glass tiles
            HStack(spacing: ChildCardMetrics.tileSpacing) {
                ForEach(ActivityType.stripOrder, id: \.self) { type in
                    let act = profile.activities.first(where: { $0.type == type })
                        ?? DailyActivity(type: type, count: 0, isCompleted: false, lastLoggedAt: nil)
                    ActivityGlassTile(activity: act)
                }
            }
            // Footer
            activityFooter(p)
        }
    }

    // MARK: Activity footer

    @ViewBuilder
    private func activityFooter(_ p: ChildCardPresentation) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(p.completedCount) / 6 entries today")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color(hex: "#6B48D4"))

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(hex: "#6B48D4").opacity(0.10))
                            .frame(height: ChildCardMetrics.progressBarHeight)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#7C5CFC"), Color(hex: "#A78BFA")],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .frame(
                                width: max(
                                    ChildCardMetrics.progressBarHeight,
                                    geo.size.width * CGFloat(p.completedCount) / 6.0
                                ),
                                height: ChildCardMetrics.progressBarHeight
                            )
                    }
                }
                .frame(height: ChildCardMetrics.progressBarHeight)
            }

            Spacer(minLength: 4)

            if let last = p.lastCareActivity {
                let cfg = last.type.cardVisual
                HStack(spacing: 4) {
                    Image(systemName: cfg.icon)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(cfg.color)
                    if let ts = last.lastLoggedAt {
                        Text("Last: \(cfg.label) · \(relativeTimeString(from: ts))")
                            .font(.caption2)
                            .foregroundStyle(Color(hex: "#8B8BA8"))
                    }
                }
            }
        }
    }

    // MARK: Absent placeholder

    private var absentPlaceholder: some View {
        ZStack {
            HStack(spacing: ChildCardMetrics.tileSpacing) {
                ForEach(0..<6, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                        .fill(Color(hex: "#E8E0F8").opacity(0.35))
                        .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)
                }
            }
            .saturation(ChildCardMetrics.absentSaturation)

            RoundedRectangle(cornerRadius: ChildCardMetrics.absentOverlayCorner, style: .continuous)
                .fill(Color(hex: "#F59E0B").opacity(0.09))
                .overlay {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.absentOverlayCorner, style: .continuous)
                        .stroke(Color(hex: "#F59E0B").opacity(0.28), lineWidth: 1)
                }

            HStack(spacing: 8) {
                Image(systemName: "moon.zzz.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(hex: "#D97706"))
                Text("Absent Today")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(hex: "#D97706"))
            }
        }
        .allowsHitTesting(false)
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
            // Soft pastel glow halo behind the circle
            Circle()
                .fill(glowColor.opacity(0.40))
                .frame(
                    width: ChildCardMetrics.avatarSize + 12,
                    height: ChildCardMetrics.avatarSize + 12
                )
                .blur(radius: ChildCardMetrics.avatarGlowBlur)

            // Gradient avatar circle
            Circle()
                .fill(gradient)
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            // Inner white shimmer ring
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), Color.white.opacity(0.20)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: ChildCardMetrics.avatarRingWidth
                )
                .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)

            // Initial
            Text(initial)
                .font(.system(size: ChildCardMetrics.avatarFont, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.22), radius: 2, y: 1)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - PremiumBadgePill

private struct PremiumBadgePill: View {
    let icon: String
    let text: String
    let tint: Color
    let glows: Bool

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
            Text(text)
                .font(.system(size: 10, weight: .bold))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, ChildCardMetrics.badgeHPadding)
        .padding(.vertical, ChildCardMetrics.badgeVPadding)
        .background {
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(tint.opacity(0.12))
            }
        }
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .strokeBorder(tint.opacity(glows ? 0.55 : 0.28), lineWidth: 1)
        }
        .shadow(color: glows ? tint.opacity(0.35) : .clear, radius: 6, y: 2)
    }
}

// MARK: - ActivityGlassTile

private struct ActivityGlassTile: View {
    let activity: DailyActivity

    private var cfg: (icon: String, color: Color, label: String) { activity.type.cardVisual }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Tile background
            RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                .fill(
                    activity.isCompleted
                        ? cfg.color.opacity(0.14)
                        : Color(hex: "#EDE8F8").opacity(0.42)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: ChildCardMetrics.tileCorner, style: .continuous)
                        .strokeBorder(
                            activity.isCompleted
                                ? cfg.color.opacity(0.28)
                                : Color.white.opacity(0.50),
                            lineWidth: 1
                        )
                }
                .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)

            // Icon
            Image(systemName: cfg.icon)
                .font(.system(size: ChildCardMetrics.tileIconSize, weight: .semibold))
                .foregroundStyle(activity.isCompleted ? cfg.color : Color(hex: "#C0BAD8"))
                .opacity(activity.isCompleted ? 1.0 : ChildCardMetrics.tileInactiveOpacity)
                .frame(width: ChildCardMetrics.tileSize, height: ChildCardMetrics.tileSize)

            // Count bubble — violet pill top-right
            if activity.count > 1 {
                Text("\(activity.count)")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(ChildCardMetrics.countBadgePadding)
                    .background(Color(hex: "#6B48D4"), in: Circle())
                    .offset(x: ChildCardMetrics.countBadgeOffset, y: -ChildCardMetrics.countBadgeOffset)
            }
        }
        .accessibilityLabel("\(cfg.label), \(activity.isCompleted ? "logged" : "not logged"), count \(activity.count)")
    }
}

// MARK: - Preview

private struct ChildCardPreviewHost: View {
    var body: some View {
        ZStack {
            // Pastel mesh background
            Color(hex: "#EDE8F8").ignoresSafeArea()
            Circle().fill(Color(hex: "#C9B8F0").opacity(0.55)).frame(width: 360).blur(radius: 80).offset(x: 150, y: -280)
            Circle().fill(Color(hex: "#B8EAE0").opacity(0.45)).frame(width: 300).blur(radius: 72).offset(x: -120, y: 120)
            Circle().fill(Color(hex: "#F4C6D0").opacity(0.45)).frame(width: 300).blur(radius: 80).offset(x: 40, y: 420)

            ScrollView {
                VStack(spacing: 14) {
                    ChildCardView(profile: .previewChenuli)
                    ChildCardView(profile: .previewDinara)
                    ChildCardView(profile: .previewDinuki)
                }
                .padding(20)
            }
        }
    }
}

#Preview("Light") { ChildCardPreviewHost().preferredColorScheme(.light) }
#Preview("Dark")                { ChildCardPreviewHost().preferredColorScheme(.dark) }

// MARK: - Preview data

private extension ChildCardProfile {
    static var previewChenuli: ChildCardProfile {
        let meal  = DailyActivity(type: .meal,             count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-600))
        let sleep = DailyActivity(type: .sleep,            count: 2, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-30))
        let nappy = DailyActivity(type: .nappy,            count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-7200))
        let learn = DailyActivity(type: .learningActivity, count: 0, isCompleted: false, lastLoggedAt: nil)
        let out   = DailyActivity(type: .outdoorPlay,      count: 0, isCompleted: false, lastLoggedAt: nil)
        let wb    = DailyActivity(type: .wellbeing,        count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(id: UUID(), name: "Chenuli", ageYears: 4, ageMonths: 1,
                                roomName: "Teddy Bear Room", avatarColor: Color(hex: "#C9B8F0"),
                                isPresent: true, hasAllergy: true, hasPhotoConsent: true,
                                hasActiveIncident: false, activities: [meal, sleep, nappy, learn, out, wb])
    }

    static var previewDinara: ChildCardProfile {
        let empty: [DailyActivity] = ActivityType.stripOrder.map {
            DailyActivity(type: $0, count: 0, isCompleted: false, lastLoggedAt: nil)
        }
        return ChildCardProfile(id: UUID(), name: "Dinara", ageYears: 4, ageMonths: 2,
                                roomName: "Panda Room", avatarColor: Color(hex: "#FAD9C1"),
                                isPresent: false, hasAllergy: true, hasPhotoConsent: false,
                                hasActiveIncident: false, activities: empty)
    }

    static var previewDinuki: ChildCardProfile {
        let meal  = DailyActivity(type: .meal,             count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-1200))
        let sleep = DailyActivity(type: .sleep,            count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-3600))
        let nappy = DailyActivity(type: .nappy,            count: 2, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-900))
        let learn = DailyActivity(type: .learningActivity, count: 1, isCompleted: true,  lastLoggedAt: Date().addingTimeInterval(-5400))
        let out   = DailyActivity(type: .outdoorPlay,      count: 0, isCompleted: false, lastLoggedAt: nil)
        let wb    = DailyActivity(type: .wellbeing,        count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(id: UUID(), name: "Dinuki", ageYears: 4, ageMonths: 0,
                                roomName: "Teddy Bear Room", avatarColor: Color(hex: "#B8EAE0"),
                                isPresent: true, hasAllergy: false, hasPhotoConsent: false,
                                hasActiveIncident: false, activities: [meal, sleep, nappy, learn, out, wb])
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
