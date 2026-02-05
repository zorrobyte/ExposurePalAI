// XPCalculationService.swift
// ExposurePal

import Foundation

/// Service for calculating XP rewards
struct XPCalculationService {
    /// Calculate total XP earned for a mission completion
    static func calculateXP(
        mission: Mission,
        tasksCompleted: Int,
        preSUDS: Int,
        postSUDS: Int,
        currentStreak: Int,
        isDailyChallenge: Bool
    ) -> XPBreakdown {
        var breakdown = XPBreakdown()

        // Base XP from difficulty
        breakdown.baseXP = mission.difficulty.baseXP

        // Task completion XP (5-15 per task based on difficulty)
        let taskXPPerTask: Int
        switch mission.difficulty {
        case .easy: taskXPPerTask = 5
        case .moderate: taskXPPerTask = 10
        case .challenging: taskXPPerTask = 15
        }
        breakdown.taskXP = tasksCompleted * taskXPPerTask

        // Daily challenge bonus
        if isDailyChallenge {
            breakdown.dailyChallengeXP = 25
        }

        // Streak bonus: +5 per day, max +35
        let streakBonus = min(currentStreak * 5, 35)
        breakdown.streakBonusXP = streakBonus

        // SUDS improvement bonus: +10 XP if anxiety decreased
        if postSUDS < preSUDS {
            breakdown.sudsImprovementXP = 10
        }

        return breakdown
    }
}

/// Breakdown of XP earned
struct XPBreakdown {
    var baseXP: Int = 0
    var taskXP: Int = 0
    var dailyChallengeXP: Int = 0
    var streakBonusXP: Int = 0
    var sudsImprovementXP: Int = 0

    var total: Int {
        baseXP + taskXP + dailyChallengeXP + streakBonusXP + sudsImprovementXP
    }

    var breakdownItems: [(label: String, xp: Int)] {
        var items: [(String, Int)] = []

        if baseXP > 0 { items.append(("Mission Complete", baseXP)) }
        if taskXP > 0 { items.append(("Tasks Completed", taskXP)) }
        if dailyChallengeXP > 0 { items.append(("Daily Challenge", dailyChallengeXP)) }
        if streakBonusXP > 0 { items.append(("Streak Bonus", streakBonusXP)) }
        if sudsImprovementXP > 0 { items.append(("Anxiety Reduction", sudsImprovementXP)) }

        return items
    }
}
