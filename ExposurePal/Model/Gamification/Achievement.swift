// Achievement.swift
// ExposurePal

import Foundation
import SwiftData

/// Achievement definition
struct Achievement: Identifiable, Equatable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let requirement: AchievementRequirement
    let xpReward: Int
}

/// Achievement unlock requirements
enum AchievementRequirement: Equatable {
    case missionsCompleted(Int)
    case streakDays(Int)
    case singleMissionXP(Int)
    case categoryMissions(MissionCategory, Int)
    case sudsReduction(Int)
    case reachLevel(Int)
    case totalXP(Int)

    /// Check if requirement is met
    func isMet(
        progress: UserProgress,
        singleMissionXP: Int = 0,
        singleMissionSUDSReduction: Int = 0
    ) -> Bool {
        switch self {
        case .missionsCompleted(let count):
            return progress.totalMissionsCompleted >= count
        case .streakDays(let days):
            return progress.currentStreak >= days || progress.longestStreak >= days
        case .singleMissionXP(let xp):
            return singleMissionXP >= xp
        case .categoryMissions(let category, let count):
            return progress.missionCount(for: category) >= count
        case .sudsReduction(let reduction):
            return singleMissionSUDSReduction >= reduction
        case .reachLevel(let level):
            return progress.currentLevel >= level
        case .totalXP(let xp):
            return progress.totalXP >= xp
        }
    }

    var description: String {
        switch self {
        case .missionsCompleted(let count):
            return "Complete \(count) mission\(count == 1 ? "" : "s")"
        case .streakDays(let days):
            return "Maintain a \(days)-day streak"
        case .singleMissionXP(let xp):
            return "Earn \(xp) XP in one mission"
        case .categoryMissions(let category, let count):
            return "Complete \(count) \(category.displayName.lowercased()) missions"
        case .sudsReduction(let reduction):
            return "Reduce anxiety by \(reduction)+ points"
        case .reachLevel(let level):
            return "Reach level \(level)"
        case .totalXP(let xp):
            return "Earn \(xp) total XP"
        }
    }
}

/// SwiftData model for tracking achievement progress
@Model
final class AchievementProgress {
    var achievementId: String
    var isUnlocked: Bool
    var unlockedAt: Date?

    init(achievementId: String, isUnlocked: Bool = false, unlockedAt: Date? = nil) {
        self.achievementId = achievementId
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
    }
}
