//
//  NurseryConnectApp.swift
//  NurseryConnect
//
//  Purpose: App entry point with SwiftData container and first-launch seeding.
//  Created by Thihansi Gunawardena on 2026-03-20.
//

import SwiftData
import SwiftUI

// MARK: - NurseryConnectApp

/// Root application type configuring persistence and the main tab interface.
@main
struct NurseryConnectApp: App {
    @Environment(\.scenePhase) private var scenePhase
    /// Shared SwiftData container for all persisted entities.
    private let modelContainer: ModelContainer
    /// Indicates disk-backed persistence failed and fallback is active.
    private let isUsingInMemoryFallback: Bool
    @State private var showSplash = true
    @StateObject private var notificationsViewModel = NotificationsViewModel()

    /// Creates the app, building an in-memory or on-disk container.
    init() {
        let schema = Schema([
            Child.self,
            DiaryEntry.self,
            IncidentReport.self,
            BodyMapMarker.self,
            AttendanceRecord.self,
            AuthorisedCollector.self
        ])
        let diskConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [diskConfiguration])
            isUsingInMemoryFallback = false
        } catch {
            // Avoid crashing into a debugger pause when the local SwiftData store is invalid.
            // The app still launches so users can continue while data issues are investigated.
            let memoryConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            do {
                modelContainer = try ModelContainer(for: schema, configurations: [memoryConfiguration])
                isUsingInMemoryFallback = true
            } catch {
                fatalError("Failed to create fallback ModelContainer: \(error.localizedDescription)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                RootTabView()
                    .task {
                        guard !isUsingInMemoryFallback else {
                            return
                        }
                        let context = ModelContext(modelContainer)
                        await SeedDataService.seedIfNeeded(modelContext: context)
                    }

                if showSplash {
                    SplashView {
                        showSplash = false
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .modelContainer(modelContainer)
            .environmentObject(notificationsViewModel)
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active else { return }
                showSplash = true
            }
        }
    }
}
