// ProfileView.swift
// ExposurePal

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(AppData.self) private var appData
    @Environment(GamificationManager.self) private var gamificationManager

    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // User Level Card
                    userLevelCard

                    // Stats Grid
                    statsGrid

                    // Achievements
                    achievementsSection

                    // Settings
                    settingsSection
                }
                .padding()
            }
            .navigationTitle("Profile")
        }
    }

    private var userLevelCard: some View {
        let progress = gamificationManager.getUserProgress()

        return VStack(spacing: 16) {
            // Avatar/Level icon
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 80, height: 80)

                Text("\(progress?.currentLevel ?? 1)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            // Level name
            Text(LevelService.levelName(for: progress?.currentLevel ?? 1))
                .font(.title2.bold())

            // XP Progress
            VStack(spacing: 8) {
                let currentXP = progress?.totalXP ?? 0
                let currentLevel = progress?.currentLevel ?? 1
                let progressToNext = LevelService.progressToNextLevel(currentXP: currentXP, currentLevel: currentLevel)
                let xpToNext = LevelService.xpForNextLevel(currentLevel: currentLevel) - currentXP

                ProgressView(value: progressToNext)
                    .tint(.blue)

                Text("\(currentXP) XP • \(xpToNext) to next level")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .card()
    }

    private var statsGrid: some View {
        let progress = gamificationManager.getUserProgress()

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "Missions",
                value: "\(progress?.totalMissionsCompleted ?? 0)",
                icon: "checkmark.circle.fill",
                color: .green
            )

            StatCard(
                title: "Current Streak",
                value: "\(progress?.currentStreak ?? 0) days",
                icon: "flame.fill",
                color: .orange
            )

            StatCard(
                title: "Longest Streak",
                value: "\(progress?.longestStreak ?? 0) days",
                icon: "trophy.fill",
                color: .yellow
            )

            StatCard(
                title: "Streak Freezes",
                value: "\(progress?.streakFreezes ?? 0)",
                icon: "snowflake",
                color: .blue
            )
        }
    }

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.headline)

                Spacer()

                let unlocked = gamificationManager.getUnlockedAchievements()
                Text("\(unlocked.count)/\(AppData.achievements.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            AchievementsGridView()
        }
        .padding()
        .card()
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preferences")
                .font(.headline)

            // Comfort Level
            HStack {
                Label("Comfort Level", systemImage: "slider.horizontal.3")
                Spacer()
                Text(appData.userProfile.comfortLevel.rawValue)
                    .foregroundStyle(.secondary)
            }

            Divider()

            // Search Radius
            HStack {
                Label("Search Radius", systemImage: "location.circle")
                Spacer()
                Text("\(appData.userProfile.preferredRadius)m")
                    .foregroundStyle(.secondary)
            }

            Divider()

            // Reset Onboarding (for testing)
            Button(role: .destructive) {
                appData.hasCompletedOnboarding = false
            } label: {
                Label("Reset Onboarding", systemImage: "arrow.counterclockwise")
            }
        }
        .padding()
        .card()
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(color)

            Text(value)
                .font(.title3.bold())

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.secondary.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    ProfileView()
        .environment(AppData.shared)
        .environment(GamificationManager())
        .modelContainer(for: [UserProgress.self, AchievementProgress.self], inMemory: true)
}
