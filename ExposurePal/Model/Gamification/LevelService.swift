// LevelService.swift
// ExposurePal

import Foundation

/// Service for level calculations and progression
struct LevelService {
    /// Level thresholds (XP required for each level)
    /// Level 1: 0, Level 2: 100, Level 3: 250, Level 4: 500, etc.
    static let levelThresholds: [Int] = [
        0,      // Level 1
        100,    // Level 2
        250,    // Level 3
        500,    // Level 4
        850,    // Level 5
        1300,   // Level 6
        1850,   // Level 7
        2500,   // Level 8
        3250,   // Level 9
        4100,   // Level 10
        5050,   // Level 11
        6100,   // Level 12
        7250,   // Level 13
        8500,   // Level 14
        9850,   // Level 15
        11300,  // Level 16
        12850,  // Level 17
        14500,  // Level 18
        16250,  // Level 19
        18100   // Level 20
    ]

    /// Level names
    static let levelNames: [String] = [
        "Beginner",       // 1
        "Novice",         // 2
        "Learner",        // 3
        "Explorer",       // 4
        "Adventurer",     // 5
        "Challenger",     // 6
        "Achiever",       // 7
        "Champion",       // 8
        "Master",         // 9
        "Expert",         // 10
        "Elite",          // 11
        "Legend",         // 12
        "Hero",           // 13
        "Warrior",        // 14
        "Conqueror",      // 15
        "Titan",          // 16
        "Guardian",       // 17
        "Sage",           // 18
        "Grandmaster",    // 19
        "Ultimate"        // 20
    ]

    /// Calculate level from total XP
    static func levelForXP(_ xp: Int) -> Int {
        for (index, threshold) in levelThresholds.enumerated().reversed() {
            if xp >= threshold {
                return index + 1
            }
        }
        return 1
    }

    /// Get XP required for a specific level
    static func xpRequiredForLevel(_ level: Int) -> Int {
        guard level > 0 && level <= levelThresholds.count else {
            return levelThresholds.last ?? 0
        }
        return levelThresholds[level - 1]
    }

    /// Get XP required for next level
    static func xpForNextLevel(currentLevel: Int) -> Int {
        let nextLevel = currentLevel + 1
        guard nextLevel <= levelThresholds.count else {
            return 0 // Max level reached
        }
        return levelThresholds[nextLevel - 1]
    }

    /// Calculate progress to next level (0.0 to 1.0)
    static func progressToNextLevel(currentXP: Int, currentLevel: Int) -> Double {
        let currentThreshold = xpRequiredForLevel(currentLevel)
        let nextThreshold = xpForNextLevel(currentLevel: currentLevel)

        guard nextThreshold > currentThreshold else {
            return 1.0 // Max level reached
        }

        let xpIntoLevel = currentXP - currentThreshold
        let xpNeeded = nextThreshold - currentThreshold

        return Double(xpIntoLevel) / Double(xpNeeded)
    }

    /// Get level name
    static func levelName(for level: Int) -> String {
        guard level > 0 && level <= levelNames.count else {
            return levelNames.last ?? "Unknown"
        }
        return levelNames[level - 1]
    }

    /// Check if user leveled up after XP gain
    static func checkLevelUp(previousXP: Int, newXP: Int) -> LevelUpResult? {
        let previousLevel = levelForXP(previousXP)
        let newLevel = levelForXP(newXP)

        if newLevel > previousLevel {
            return LevelUpResult(
                oldLevel: previousLevel,
                newLevel: newLevel,
                newLevelName: levelName(for: newLevel)
            )
        }

        return nil
    }
}

/// Result of a level up check
struct LevelUpResult {
    let oldLevel: Int
    let newLevel: Int
    let newLevelName: String
}
