//
//  MyChildrenListView.swift
//  NurseryConnect
//
//  Purpose: Assigned children grid with quick log entry point.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-02
//

import SwiftData
import SwiftUI

// MARK: - MyChildrenListView

/// Root list of children visible to the keyworker.
struct MyChildrenListView: View {
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var isPresentingQuickLog = false
    @State private var quickLogChild: Child?
    @State private var quickLogType: DiaryEntryType?
    @State private var isPresentingAddEntry = false
    
    private var assignedCount: Int {
        childListViewModel.children.count
    }
    
    private var checkedInCount: Int {
        childListViewModel.children.reduce(into: 0) { count, child in
            if childListViewModel.todayEntryCount(for: child.id) > 0 {
                count += 1
            }
        }
    }
    
    private var allergyCount: Int {
        childListViewModel.children.filter { !$0.allergies.isEmpty }.count
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.softBackground,
                    Color.primaryTeal.opacity(0.12),
                    Color.softBackground
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.white.opacity(0.22))
                .frame(width: 260, height: 260)
                .blur(radius: 44)
                .offset(x: 140, y: -280)
                .allowsHitTesting(false)

            Circle()
                .fill(Color.primaryTeal.opacity(0.18))
                .frame(width: 220, height: 220)
                .blur(radius: 54)
                .offset(x: -140, y: -160)
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 18) {
                    header
                    quickInsightRow
                    if childListViewModel.children.isEmpty {
                        EmptyStateView(
                            icon: "person.2.slash",
                            title: "No assigned children",
                            message: "When children are assigned to you they will appear here."
                        )
                    } else {
                        ForEach(childListViewModel.children, id: \.id) { child in
                            NavigationLink {
                                ChildDiaryView(child: child)
                            } label: {
                                ChildSummaryCard(
                                    child: child,
                                    todayCount: childListViewModel.todayEntryCount(for: child.id)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text(
                        "You are viewing only the children assigned to you in compliance with UK GDPR data minimisation principles."
                    )
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 2)
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.vertical, 12)
            }
        }
        .accessibilityIdentifier("MyChildrenList")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Text("Children")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Color.primaryTeal)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isPresentingQuickLog = true
                } label: {
                    Image(systemName: "person.badge.plus")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.primaryTeal)
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.45), lineWidth: 1)
                        )
                        .shadow(color: Color.primaryTeal.opacity(0.16), radius: 10, y: 4)
                }
                .accessibilityLabel(Text("Quick log diary entry"))
                .accessibilityIdentifier("QuickLogButton")
            }
        }
        .onAppear {
            childListViewModel.refresh()
        }
        .confirmationDialog("Quick Log", isPresented: $isPresentingQuickLog, titleVisibility: .visible) {
            ForEach(childListViewModel.children, id: \.id) { child in
                Button(child.preferredName) {
                    quickLogChild = child
                    quickLogType = nil
                    isPresentingQuickLog = false
                    isPresentingAddEntry = true
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $isPresentingAddEntry, onDismiss: {
            quickLogChild = nil
            quickLogType = nil
        }) {
            if let child = quickLogChild {
                AddDiaryEntryView(
                    modelContext: modelContext,
                    child: child,
                    initialType: quickLogType ?? .activity
                )
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            ChildAvatarView(
                name: "Children",
                colorHex: "#2A7F7F",
                size: 44
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(Date().ncFormattedMediumDate())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                Text("Keyworker: \(AppConstants.currentKeyworkerName)")
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.38), lineWidth: 1)
        )
        .shadow(color: Color.primaryTeal.opacity(0.08), radius: 12, y: 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var quickInsightRow: some View {
        HStack(spacing: 10) {
            InsightChip(
                title: "Assigned",
                value: "\(assignedCount)",
                icon: "person.2.fill",
                tint: Color.primaryTeal
            )
            InsightChip(
                title: "Checked In",
                value: "\(checkedInCount)",
                icon: "checkmark.circle.fill",
                tint: Color.green
            )
            InsightChip(
                title: "Allergies",
                value: "\(allergyCount)",
                icon: "allergens.fill",
                tint: Color.alertRed
            )
        }
    }
}

// MARK: - ChildSummaryCard

private struct ChildSummaryCard: View {
    let child: Child
    let todayCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.58), Color.white.opacity(0.16)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 66, height: 66)
                    ChildAvatarView(
                        name: child.preferredName.isEmpty ? child.fullName : child.preferredName,
                        colorHex: child.profileColorHex,
                        size: 58
                    )
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(displayName)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.textPrimary)
                    Text(ageSummary)
                        .font(.headline.weight(.medium))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer(minLength: 0)
                statusPill
            }
            detailCard
        }
        .padding(16)
        .background(glassBackground, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(cardStroke, lineWidth: 1.2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.16), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: shadowTint, radius: 16, y: 8)
    }

    private var displayName: String {
        child.preferredName.isEmpty ? child.fullName : child.preferredName
    }

    private var isCheckedIn: Bool {
        todayCount > 0
    }

    private var ageSummary: String {
        let components = Calendar.current.dateComponents([.year, .month], from: child.dateOfBirth, to: Date())
        let years = max(components.year ?? 0, 0)
        let months = max(components.month ?? 0, 0)
        return "\(years)y \(months)m"
    }

    private var glassBackground: some ShapeStyle {
        .ultraThinMaterial
    }

    private var cardStroke: Color {
        child.allergies.isEmpty ? Color.white.opacity(0.42) : Color.alertRed.opacity(0.2)
    }

    private var shadowTint: Color {
        child.allergies.isEmpty ? Color.primaryTeal.opacity(0.12) : Color.alertRed.opacity(0.1)
    }

    @ViewBuilder
    private var statusPill: some View {
        if !isCheckedIn {
            Text("Absent")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.4), lineWidth: 1)
                )
        } else if child.allergies.isEmpty {
            Label("Checked In", systemImage: "checkmark.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.primaryTeal)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.46), lineWidth: 1)
                )
        } else {
            Label("Allergy", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.alertRed)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.alertRed.opacity(0.4), lineWidth: 1)
                )
        }
    }

    @ViewBuilder
    private var detailCard: some View {
        if !isCheckedIn {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(child.allergies.isEmpty ? "NEXT SCHEDULED ITEMS" : "CURRENT ACTIVITY")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.textSecondary)
                if child.allergies.isEmpty {
                    HStack {
                        Label("ROOM", systemImage: "door.left.hand.open")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer(minLength: 0)
                        Text(child.roomName)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
                    }
                    HStack {
                        Label("TODAY", systemImage: "clock.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer(minLength: 0)
                        Text("\(todayCount) entries")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
                    }
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "paintpalette.fill")
                            .font(.title3)
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Room Activity")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.textSecondary)
                            Text("Observing and participating")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.textPrimary)
                        }
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.36), lineWidth: 1)
            )
        }
    }
}

private struct InsightChip: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 11)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.4), lineWidth: 1)
        )
        .shadow(color: tint.opacity(0.1), radius: 8, y: 4)
    }
}

#Preview {
    NavigationStack {
        MyChildrenListView()
    }
    .environmentObject(ChildListViewModel())
    .environmentObject(IncidentViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
