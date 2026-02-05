// ExposurePalApp.swift
// ExposurePal

import SwiftUI
import SwiftData

@main
struct ExposurePalApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(for: UserProgress.self, CompletedMission.self, AchievementProgress.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(AppData.shared)
                .environment(LocationManager.shared)
                .modelContainer(modelContainer)
        }
    }
}
