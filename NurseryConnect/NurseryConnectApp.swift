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
    /// Shared SwiftData container for all persisted entities.
    private let modelContainer: ModelContainer
    /// Indicates disk-backed persistence failed and fallback is active.
    private let isUsingInMemoryFallback: Bool
    @State private var showSplash = true
    @StateObject private var notificationsViewModel = NotificationsViewModel()
    private static let storeName = "NurseryConnect"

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
        let diskConfiguration = ModelConfiguration(
            Self.storeName,
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [diskConfiguration])
            isUsingInMemoryFallback = false
        } catch {
            // Attempt disk-store recovery once by clearing persisted files.
            _ = try? Self.resetDiskStoreFilesIfPresent()
            if let recoveredContainer = try? ModelContainer(for: schema, configurations: [diskConfiguration]) {
                modelContainer = recoveredContainer
                isUsingInMemoryFallback = false
            } else {
                // Last-resort fallback keeps the app launchable, but data won't persist.
                let memoryConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                do {
                    modelContainer = try ModelContainer(for: schema, configurations: [memoryConfiguration])
                    isUsingInMemoryFallback = true
                } catch {
                    fatalError("Failed to create fallback ModelContainer: \(error.localizedDescription)")
                }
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
        }
    }
}

private extension NurseryConnectApp {
    static var appSupportDirectory: URL {
        let supportDirectory = URL.applicationSupportDirectory
        return supportDirectory.appending(path: Bundle.main.bundleIdentifier ?? "NurseryConnect")
    }

    static func resetDiskStoreFilesIfPresent() throws {
        let fileManager = FileManager.default
        let directory = appSupportDirectory
        if !fileManager.fileExists(atPath: directory.path) {
            return
        }

        let files = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        for file in files {
            try fileManager.removeItem(at: file)
        }
    }
}
