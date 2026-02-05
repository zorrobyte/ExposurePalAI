// GamificationManager.swift
// ExposurePal

import Foundation
import SwiftData

/// Orchestrates all gamification features
@Observable
@MainActor
final class GamificationManager {
    private var modelContext: ModelContext?

    init() {}

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // MARK: - Progress Management

    /// Get or create user progress
    func getUserProgress() -> UserProgress? {
        guard let modelContext = modelContext else { return nil }

        let descriptor = FetchDescriptor<UserProgress>()
        do {
            let results = try modelContext.fetch(descriptor)
            if let existing = results.first {
                return existing
            }

            // Create new progress
            let newProgress = UserProgress()
            modelContext.insert(newProgress)
            try modelContext.save()
            return newProgress
        } catch {
            print("Error fetching/creating user progress: \(error)")
            return nil
        }
    }

    // MARK: - Mission Completion

    /// Process mission completion with all gamification updates
    func completeMission(
        mission: Mission,
        preSUDS: Int,
        postSUDS: Int,
        tasksCompleted: Int,
        isDailyChallenge: Bool
    ) -> MissionCompletionResult? {
        guard let progress = getUserProgress() else { return nil }

        // Calculate XP
        let xpBreakdown = XPCalculationService.calculateXP(
            mission: mission,
            tasksCompleted: tasksCompleted,
            preSUDS: preSUDS,
            postSUDS: postSUDS,
            currentStreak: progress.currentStreak,
            isDailyChallenge: isDailyChallenge
        )

        let previousXP = progress.totalXP

        // Update progress
        progress.totalXP += xpBreakdown.total
        progress.totalMissionsCompleted += 1
        progress.incrementMissionCount(for: mission.category)

        // Update streak
        StreakService.recordMissionCompletion(progress: progress)

        // Check level up
        let levelUp = LevelService.checkLevelUp(
            previousXP: previousXP,
            newXP: progress.totalXP
        )

        if let levelUp = levelUp {
            progress.currentLevel = levelUp.newLevel
        }

        // Check achievements
        let newAchievements = checkForNewAchievements(
            progress: progress,
            singleMissionXP: xpBreakdown.total,
            singleMissionSUDSReduction: preSUDS - postSUDS
        )

        // Save completed mission to history
        saveCompletedMission(
            mission: mission,
            preSUDS: preSUDS,
            postSUDS: postSUDS,
            xpEarned: xpBreakdown.total,
            tasksCompleted: tasksCompleted
        )

        // Save changes
        try? modelContext?.save()

        return MissionCompletionResult(
            xpBreakdown: xpBreakdown,
            levelUp: levelUp,
            newAchievements: newAchievements,
            newStreak: progress.currentStreak
        )
    }

    // MARK: - Achievement Checking

    /// Check for newly unlocked achievements
    private func checkForNewAchievements(
        progress: UserProgress,
        singleMissionXP: Int,
        singleMissionSUDSReduction: Int
    ) -> [Achievement] {
        guard let modelContext = modelContext else { return [] }

        var newlyUnlocked: [Achievement] = []

        for achievement in AppData.achievements {
            // Check if already unlocked
            let achievementId = achievement.id
            let descriptor = FetchDescriptor<AchievementProgress>(
                predicate: #Predicate { $0.achievementId == achievementId }
            )

            do {
                let results = try modelContext.fetch(descriptor)
                if let existing = results.first, existing.isUnlocked {
                    continue // Already unlocked
                }

                // Check if requirement is now met
                if achievement.requirement.isMet(
                    progress: progress,
                    singleMissionXP: singleMissionXP,
                    singleMissionSUDSReduction: singleMissionSUDSReduction
                ) {
                    // Unlock achievement
                    if let existing = results.first {
                        existing.isUnlocked = true
                        existing.unlockedAt = Date()
                    } else {
                        let newProgress = AchievementProgress(
                            achievementId: achievement.id,
                            isUnlocked: true,
                            unlockedAt: Date()
                        )
                        modelContext.insert(newProgress)
                    }

                    // Award XP
                    progress.totalXP += achievement.xpReward

                    newlyUnlocked.append(achievement)
                }
            } catch {
                print("Error checking achievement \(achievement.id): \(error)")
            }
        }

        return newlyUnlocked
    }

    // MARK: - History

    /// Save completed mission to history
    private func saveCompletedMission(
        mission: Mission,
        preSUDS: Int,
        postSUDS: Int,
        xpEarned: Int,
        tasksCompleted: Int
    ) {
        guard let modelContext = modelContext else { return }

        let completed = CompletedMission(
            missionId: mission.id,
            title: mission.title,
            missionDescription: mission.description,
            difficulty: mission.difficulty,
            category: mission.category,
            preSUDS: preSUDS,
            postSUDS: postSUDS,
            xpEarned: xpEarned,
            tasksCompleted: tasksCompleted,
            totalTasks: mission.tasks.count,
            locationName: mission.targetPOI
        )

        modelContext.insert(completed)
    }

    /// Get mission history
    func getMissionHistory() -> [CompletedMission] {
        guard let modelContext = modelContext else { return [] }

        let descriptor = FetchDescriptor<CompletedMission>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching mission history: \(error)")
            return []
        }
    }

    /// Get unlocked achievements
    func getUnlockedAchievements() -> Set<String> {
        guard let modelContext = modelContext else { return [] }

        let descriptor = FetchDescriptor<AchievementProgress>(
            predicate: #Predicate { $0.isUnlocked == true }
        )

        do {
            let results = try modelContext.fetch(descriptor)
            return Set(results.map { $0.achievementId })
        } catch {
            print("Error fetching achievements: \(error)")
            return []
        }
    }
}

/// Result of completing a mission
struct MissionCompletionResult {
    let xpBreakdown: XPBreakdown
    let levelUp: LevelUpResult?
    let newAchievements: [Achievement]
    let newStreak: Int
}
