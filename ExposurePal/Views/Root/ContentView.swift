// ContentView.swift
// ExposurePal

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppData.self) private var appData
    @Environment(\.modelContext) private var modelContext

    @State private var selectedTab: Tab = .home
    @State private var gamificationManager = GamificationManager()

    enum Tab {
        case home
        case history
        case profile
    }

    var body: some View {
        Group {
            if appData.hasCompletedOnboarding {
                mainTabView
            } else {
                OnboardingFlow()
            }
        }
        .onAppear {
            gamificationManager.setModelContext(modelContext)
        }
        .environment(gamificationManager)
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(Tab.home)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(Tab.history)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(Tab.profile)
        }
    }
}

#Preview {
    ContentView()
        .environment(AppData.shared)
        .environment(LocationManager.shared)
        .modelContainer(for: [UserProgress.self, CompletedMission.self, AchievementProgress.self], inMemory: true)
}
