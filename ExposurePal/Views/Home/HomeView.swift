// HomeView.swift
// ExposurePal

import SwiftUI
import SwiftData
import FoundationModels

struct HomeView: View {
    @Environment(AppData.self) private var appData
    @Environment(LocationManager.self) private var locationManager
    @Environment(GamificationManager.self) private var gamificationManager

    @State private var showMissionDetail: Mission?
    @State private var missionPlanner: MissionPlanner?
    @State private var isGeneratingMission = false

    private let model = SystemLanguageModel.default

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Streak and XP Cards
                    HStack(spacing: 12) {
                        StreakCard()
                        XPLevelCard()
                    }
                    .padding(.horizontal)

                    // Daily Challenge
                    DailyChallengeCard(
                        onGenerate: generateDailyChallenge,
                        isGenerating: isGeneratingMission
                    )
                    .padding(.horizontal)

                    // Mission Browse Section
                    MissionBrowseSection(
                        onSelectMission: { mission in
                            showMissionDetail = mission
                        },
                        onGenerateMission: generateMission
                    )
                }
                .padding(.vertical)
            }
            .navigationTitle("ExposurePal")
            .sheet(item: $showMissionDetail) { mission in
                MissionDetailView(mission: mission)
            }
            .onAppear {
                setupMissionPlanner()
            }
        }
    }

    private func setupMissionPlanner() {
        guard missionPlanner == nil else { return }

        if model.availability == .available {
            missionPlanner = MissionPlanner(
                userProfile: appData.userProfile,
                locationManager: locationManager
            )
            missionPlanner?.prewarm()
        }
    }

    private func generateDailyChallenge() {
        guard let planner = missionPlanner else {
            // Use fallback mission
            if let fallback = AppData.defaultMissions.randomElement() {
                appData.dailyChallenge = fallback
                showMissionDetail = fallback
            }
            return
        }

        isGeneratingMission = true

        Task {
            do {
                try await planner.generateDailyChallenge()

                await MainActor.run {
                    if let mission = planner.getFinalMission() {
                        appData.dailyChallenge = mission
                        showMissionDetail = mission
                    } else if let fallback = AppData.defaultMissions.randomElement() {
                        showMissionDetail = fallback
                    }
                    isGeneratingMission = false
                }
            } catch {
                await MainActor.run {
                    // Use fallback
                    if let fallback = AppData.defaultMissions.randomElement() {
                        showMissionDetail = fallback
                    }
                    isGeneratingMission = false
                }
            }
        }
    }

    private func generateMission(category: MissionCategory, difficulty: MissionDifficulty) {
        guard let planner = missionPlanner else {
            // Use fallback mission matching category
            if let fallback = AppData.defaultMissions.first(where: { $0.category == category }) {
                showMissionDetail = fallback
            }
            return
        }

        isGeneratingMission = true

        Task {
            do {
                try await planner.generateMission(category: category, difficulty: difficulty)

                await MainActor.run {
                    if let mission = planner.getFinalMission() {
                        showMissionDetail = mission
                    } else if let fallback = AppData.defaultMissions.first(where: { $0.category == category }) {
                        showMissionDetail = fallback
                    }
                    isGeneratingMission = false
                }
            } catch {
                await MainActor.run {
                    // Use fallback
                    if let fallback = AppData.defaultMissions.first(where: { $0.category == category }) {
                        showMissionDetail = fallback
                    }
                    isGeneratingMission = false
                }
            }
        }
    }
}

// MARK: - Daily Challenge Card

struct DailyChallengeCard: View {
    let onGenerate: () -> Void
    let isGenerating: Bool

    private let model = SystemLanguageModel.default

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text("Daily Challenge")
                    .font(.headline)
                Spacer()
            }

            if model.availability == .available {
                Text("Get a personalized mission generated just for you using AI.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("Complete today's challenge to earn bonus XP!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button(action: onGenerate) {
                HStack {
                    if isGenerating {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "sparkles")
                    }
                    Text(isGenerating ? "Generating..." : "Generate Challenge")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isGenerating)
        }
        .padding()
        .card()
    }
}

#Preview {
    HomeView()
        .environment(AppData.shared)
        .environment(LocationManager.shared)
        .environment(GamificationManager())
        .modelContainer(for: [UserProgress.self, CompletedMission.self], inMemory: true)
}
