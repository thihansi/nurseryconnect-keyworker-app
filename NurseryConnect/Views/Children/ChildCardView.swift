//
//  ChildCardView.swift
//  NurseryConnect
//
//  Purpose: Keyworker roster card — identity, compliance badges, activity strip, last entry.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - Constants

private enum ChildCardMetrics {
    static let cornerRadius: CGFloat = 16
    static let contentPadding: CGFloat = 14
    static let accentWidth: CGFloat = 4
    static let accentCorner: CGFloat = 2
    static let avatarSize: CGFloat = 48
    static let avatarInitialSize: CGFloat = 20
    static let capsuleSize: CGFloat = 44
    static let capsuleCorner: CGFloat = 10
    static let stripSpacing: CGFloat = 6
    static let badgeHPadding: CGFloat = 4
    static let badgeVPadding: CGFloat = 6
    static let shadowOpacity: Double = 0.06
    static let shadowRadius: CGFloat = 8
    static let shadowYOffset: CGFloat = 2
    static let absentStripSaturation: CGFloat = 0.3
}

// MARK: - Presentation (derived state — kept out of `body`)

private struct ChildCardPresentation {
    let profile: ChildCardProfile

    var completedActivityCount: Int {
        profile.activities.filter(\.isCompleted).count
    }

    /// Most recently logged completed care activity today (exclude attendance-only rows via aggregates).
    var lastCompletedCareActivity: DailyActivity? {
        profile.activities
            .compactMap { act -> (DailyActivity, Date)? in
                guard act.isCompleted, let t = act.lastLoggedAt else { return nil }
                return (act, t)
            }
            .max(by: { $0.1 < $1.1 })?
            .0
    }

    var accessibilitySummary: String {
        let allergy = profile.hasAllergy ? ", allergy recorded" : ""
        let photo = profile.hasPhotoConsent ? "" : ", photography consent not given"
        let incident = profile.hasActiveIncident ? ", open incident" : ""
        return "\(profile.name), \(profile.ageYears) years \(profile.ageMonths) months, \(profile.isPresent ? "present" : "absent"), \(completedActivityCount) of 6 activities logged\(allergy)\(photo)\(incident)"
    }
}

// MARK: - ChildCardView

struct ChildCardView: View {
    let profile: ChildCardProfile

    private var presentation: ChildCardPresentation {
        ChildCardPresentation(profile: profile)
    }

    var body: some View {
        let p = presentation
        HStack(alignment: .stretch, spacing: 0) {
            accentBar
            mainColumn(presentation: p)
        }
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous))
        .shadow(
            color: Color.black.opacity(ChildCardMetrics.shadowOpacity),
            radius: ChildCardMetrics.shadowRadius,
            x: 0,
            y: ChildCardMetrics.shadowYOffset
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(p.accessibilitySummary))
    }

    private var accentBar: some View {
        RoundedRectangle(cornerRadius: ChildCardMetrics.accentCorner, style: .continuous)
            .fill(accentStripeColor)
            .frame(width: ChildCardMetrics.accentWidth)
    }

    private var accentStripeColor: Color {
        profile.isPresent ? Color.successGreen : Color(.systemOrange).opacity(0.6)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
            .fill(Color.white.opacity(0.78))
            .overlay {
                RoundedRectangle(cornerRadius: ChildCardMetrics.cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.42), lineWidth: 1)
            }
    }

    private func mainColumn(presentation p: ChildCardPresentation) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            topRow
            activityZone(presentation: p)
            footerRow(presentation: p)
        }
        .padding(ChildCardMetrics.contentPadding)
    }

    private var topRow: some View {
        HStack(alignment: .top, spacing: 12) {
            CircleAvatarView(name: profile.name, fillColor: profile.avatarColor)

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 4) {
                    Text("\(profile.ageYears)y \(profile.ageMonths)m")
                    Image(systemName: "building.2")
                        .font(.caption.weight(.semibold))
                    Text(profile.roomName)
                }
                .font(.system(size: 13))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            badgeColumn
        }
    }

    private var badgeColumn: some View {
        VStack(alignment: .trailing, spacing: 4) {
            if profile.hasAllergy {
                BadgePill(icon: "exclamationmark.triangle.fill", text: "Allergy", color: Color.alertRed)
            }
            if profile.hasActiveIncident {
                BadgePill(icon: "exclamationmark.shield.fill", text: "Incident", color: Color.warningAmber)
            }
            if !profile.hasPhotoConsent {
                BadgePill(icon: SFSymbolCompat.noPhotoConsent, text: "No Photo", color: Color.warningAmber)
            }
            if !profile.isPresent {
                BadgePill(icon: "moon.zzz.fill", text: "Absent Today", color: Color.textTertiary)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private func activityZone(presentation p: ChildCardPresentation) -> some View {
        Group {
            if profile.isPresent {
                presentActivityStrip(completedCount: p.completedActivityCount)
            } else {
                absentActivityStrip(completedCount: p.completedActivityCount)
            }
        }
        .animation(.spring(), value: profile.isPresent)
    }

    private func presentActivityStrip(completedCount: Int) -> some View {
        let activities = profile.activities
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: ChildCardMetrics.stripSpacing) {
                ForEach(activities, id: \.type) { activity in
                    ActivityIconCapsule(activity: activity)
                }
            }
            Text("\(completedCount) / 6 today")
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.textSecondary)
        }
    }

    private func absentActivityStrip(completedCount: Int) -> some View {
        ZStack {
            presentActivityStrip(completedCount: completedCount)
                .saturation(ChildCardMetrics.absentStripSaturation)
                .allowsHitTesting(false)

            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.softBackground.opacity(0.92))

            Text("Absent Today")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func footerRow(presentation p: ChildCardPresentation) -> some View {
        if profile.isPresent, let last = p.lastCompletedCareActivity {
            let cfg = last.type.cardVisual
            HStack(spacing: 6) {
                Image(systemName: cfg.icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                Text(cfg.label)
                Text("·")
                if let ts = last.lastLoggedAt {
                    Text(relativeTimeString(from: ts))
                }
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.textSecondary)
        }
    }
}

// MARK: - Circle avatar (single initial)

private struct CircleAvatarView: View {
    let name: String
    let fillColor: Color

    private var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let ch = trimmed.first else { return "?" }
        return String(ch).uppercased()
    }

    var body: some View {
        Text(initial)
            .font(.system(size: ChildCardMetrics.avatarInitialSize, weight: .semibold, design: .default))
            .foregroundStyle(Color.white)
            .frame(width: ChildCardMetrics.avatarSize, height: ChildCardMetrics.avatarSize)
            .background(fillColor)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

// MARK: - Badge pill

private struct BadgePill: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2.weight(.bold))
            Text(text)
                .font(.caption2.weight(.bold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, ChildCardMetrics.badgeHPadding)
        .padding(.vertical, ChildCardMetrics.badgeVPadding)
        .background(color.opacity(0.15), in: Capsule())
    }
}

// MARK: - Activity capsule

private struct ActivityIconCapsule: View {
    let activity: DailyActivity

    private var config: (icon: String, color: Color, label: String) {
        activity.type.cardVisual
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: ChildCardMetrics.capsuleCorner, style: .continuous)
                .fill(activity.isCompleted ? config.color.opacity(0.15) : Color(.systemGray6))
                .frame(width: ChildCardMetrics.capsuleSize, height: ChildCardMetrics.capsuleSize)

            Image(systemName: config.icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(activity.isCompleted ? config.color : Color(.systemGray3))

            if activity.count > 1 {
                Text("\(activity.count)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .padding(4)
                    .background(config.color)
                    .clipShape(Circle())
                    .offset(x: 4, y: -4)
            }
        }
        .accessibilityLabel(Text("\(config.label), \(activity.isCompleted ? "logged" : "not logged"), count \(activity.count)"))
    }
}

// MARK: - Preview

#Preview("Child cards") {
    ScrollView {
        VStack(spacing: 16) {
            ChildCardView(profile: ChildCardProfile.previewChenuli)
            ChildCardView(profile: ChildCardProfile.previewDinara)
        }
        .padding()
    }
    .background(Color.softBackground.ignoresSafeArea())
}

private extension ChildCardProfile {
    static var previewChenuli: ChildCardProfile {
        let id = UUID()
        let meal = DailyActivity(type: .meal, count: 1, isCompleted: true, lastLoggedAt: Date().addingTimeInterval(-600))
        let sleep = DailyActivity(type: .sleep, count: 1, isCompleted: true, lastLoggedAt: Date().addingTimeInterval(-3600))
        let nappy = DailyActivity(type: .nappy, count: 2, isCompleted: true, lastLoggedAt: Date().addingTimeInterval(-7200))
        let outdoor = DailyActivity(type: .outdoorPlay, count: 1, isCompleted: true, lastLoggedAt: Date().addingTimeInterval(-9000))
        let learning = DailyActivity(type: .learningActivity, count: 0, isCompleted: false, lastLoggedAt: nil)
        let wellbeing = DailyActivity(type: .wellbeing, count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(
            id: id,
            name: "Chenuli",
            ageYears: 3,
            ageMonths: 8,
            roomName: "Rainbow Room",
            avatarColor: Color.ncFromProfileHex("#B8A4E8"),
            isPresent: true,
            hasAllergy: true,
            hasPhotoConsent: true,
            hasActiveIncident: false,
            activities: [meal, sleep, nappy, outdoor, learning, wellbeing]
        )
    }

    static var previewDinara: ChildCardProfile {
        let meal = DailyActivity(type: .meal, count: 0, isCompleted: false, lastLoggedAt: nil)
        let sleep = DailyActivity(type: .sleep, count: 0, isCompleted: false, lastLoggedAt: nil)
        let nappy = DailyActivity(type: .nappy, count: 0, isCompleted: false, lastLoggedAt: nil)
        let outdoor = DailyActivity(type: .outdoorPlay, count: 0, isCompleted: false, lastLoggedAt: nil)
        let learning = DailyActivity(type: .learningActivity, count: 0, isCompleted: false, lastLoggedAt: nil)
        let wellbeing = DailyActivity(type: .wellbeing, count: 0, isCompleted: false, lastLoggedAt: nil)
        return ChildCardProfile(
            id: UUID(),
            name: "Dinara",
            ageYears: 4,
            ageMonths: 2,
            roomName: "Sunshine Room",
            avatarColor: Color.ncFromProfileHex("#7EC8E3"),
            isPresent: false,
            hasAllergy: false,
            hasPhotoConsent: false,
            hasActiveIncident: false,
            activities: [meal, sleep, nappy, outdoor, learning, wellbeing]
        )
    }

    init(
        id: UUID,
        name: String,
        ageYears: Int,
        ageMonths: Int,
        roomName: String,
        avatarColor: Color,
        isPresent: Bool,
        hasAllergy: Bool,
        hasPhotoConsent: Bool,
        hasActiveIncident: Bool,
        activities: [DailyActivity]
    ) {
        self.id = id
        self.name = name
        self.ageYears = ageYears
        self.ageMonths = ageMonths
        self.roomName = roomName
        self.avatarColor = avatarColor
        self.isPresent = isPresent
        self.hasAllergy = hasAllergy
        self.hasPhotoConsent = hasPhotoConsent
        self.hasActiveIncident = hasActiveIncident
        self.activities = activities
    }
}
