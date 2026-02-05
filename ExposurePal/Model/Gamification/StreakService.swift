// StreakService.swift
// ExposurePal

import Foundation

/// Service for managing streak calculations and updates
struct StreakService {
    /// Check and update streak based on last mission date
    /// Call this when the app launches and after mission completion
    static func updateStreak(
        progress: UserProgress,
        currentDate: Date = Date()
    ) {
        let calendar = Calendar.current

        // If no previous mission, nothing to update
        guard let lastMissionDate = progress.lastMissionDate else {
            return
        }

        let lastMissionDay = calendar.startOfDay(for: lastMissionDate)
        let today = calendar.startOfDay(for: currentDate)

        guard let daysSinceLastMission = calendar.dateComponents(
            [.day],
            from: lastMissionDay,
            to: today
        ).day else {
            return
        }

        switch daysSinceLastMission {
        case 0:
            // Same day - streak continues, no change needed
            break
        case 1:
            // Yesterday - streak continues, already handled at completion
            break
        case 2:
            // Missed one day - use streak freeze if available
            if progress.streakFreezes > 0 {
                progress.streakFreezes -= 1
                // Streak preserved
            } else {
                // Reset streak
                progress.currentStreak = 0
            }
        default:
            // Missed multiple days - reset streak (freeze can only save one day)
            progress.currentStreak = 0
        }
    }

    /// Record a mission completion and update streak
    static func recordMissionCompletion(
        progress: UserProgress,
        currentDate: Date = Date()
    ) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: currentDate)

        if let lastMissionDate = progress.lastMissionDate {
            let lastMissionDay = calendar.startOfDay(for: lastMissionDate)

            if lastMissionDay == today {
                // Already completed a mission today - don't increase streak
                progress.lastMissionDate = currentDate
                return
            }

            let daysSinceLastMission = calendar.dateComponents(
                [.day],
                from: lastMissionDay,
                to: today
            ).day ?? 0

            if daysSinceLastMission == 1 {
                // Consecutive day - increase streak
                progress.currentStreak += 1
            } else if daysSinceLastMission == 2 && progress.streakFreezes > 0 {
                // Missed one day but have freeze - use it and continue streak
                progress.streakFreezes -= 1
                progress.currentStreak += 1
            } else {
                // Gap too large - start new streak
                progress.currentStreak = 1
            }
        } else {
            // First mission ever
            progress.currentStreak = 1
        }

        // Update longest streak if current exceeds it
        if progress.currentStreak > progress.longestStreak {
            progress.longestStreak = progress.currentStreak
        }

        progress.lastMissionDate = currentDate
    }

    /// Get streak status message
    static func streakStatusMessage(streak: Int) -> String {
        switch streak {
        case 0:
            return "Start your streak today!"
        case 1:
            return "Great start! Keep it going tomorrow."
        case 2...6:
            return "You're building momentum!"
        case 7...13:
            return "One week strong! 💪"
        case 14...29:
            return "Two weeks! You're unstoppable!"
        case 30...59:
            return "A whole month! Amazing dedication!"
        case 60...89:
            return "Two months! You're a champion!"
        default:
            return "Incredible! \(streak) days and counting!"
        }
    }

    /// Check if streak is at risk (no mission completed today)
    static func isStreakAtRisk(
        lastMissionDate: Date?,
        currentDate: Date = Date()
    ) -> Bool {
        guard let lastMissionDate = lastMissionDate else {
            return false // No streak to lose
        }

        let calendar = Calendar.current
        let lastMissionDay = calendar.startOfDay(for: lastMissionDate)
        let today = calendar.startOfDay(for: currentDate)

        return lastMissionDay < today
    }
}
