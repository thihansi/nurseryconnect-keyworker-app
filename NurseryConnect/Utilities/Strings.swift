//
//  Strings.swift
//  NurseryConnect
//
//  Purpose: User-visible copy grouped by screen for localization-friendly access.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-08
//

import Foundation

// MARK: - Strings

/// Centralized UI strings for the keyworker app.
enum Strings {
    // MARK: ChildList
    enum ChildList {
        static let navigationTitle = "My Children"
        /// Small caps label above the practitioner name on the roster hero card.
        static let heroRosterEyebrow = "Your roster"
        static let heroGreetingMorning = "Good morning"
        static let heroGreetingAfternoon = "Good afternoon"
        static let heroGreetingEvening = "Good evening"
        /// Overnight / very early hours before morning greeting window.
        static let heroGreetingNight = "Hello"
        static let searchPlaceholder = "Search children…"
        static let complianceFooter = "Viewing assigned children only · UK GDPR Data Minimisation"
        static let unsubmittedIncidentTitle = "Unsubmitted Incident"
        static let unsubmittedIncidentMessage = "A draft incident report is pending review"
        static let lastUpdatedPrefix = "Last updated"
        static let presentLabel = "present"
        static let updatedJustNow = "Updated just now"
        static let loadingChildren = "Loading children…"
        static let loadErrorTitle = "Could not load children"
        static let loadErrorMessage = "Tap Try again below or pull to refresh."
        static let loadErrorRetry = "Try again"
        static let noAssignedTitle = "No assigned children"
        static let noAssignedMessage = "When children are assigned to you they will appear here."
        static let noSearchTitle = "No children match"
        static let noSearchMessage = "Try clearing your search or changing the filter."
    }

    // MARK: QuickLog
    enum QuickLog {
        static let sheetTitle = "Quick Log"
        static let searchPlaceholder = "Search child…"
        static let fabAccessibilityLabel = "Quick log entry"
        static let swipeQuickLog = "Quick Log"
        static let swipeViewProfile = "View Profile"
    }

    // MARK: Accessibility
    enum A11y {
        static let goToUnsubmittedIncident = "Go to unsubmitted incident report"
        static let photographyConsentNotGiven = "Photography consent not given"
        static let timestampComplianceInfo = "Timestamp compliance information"
    }
}
