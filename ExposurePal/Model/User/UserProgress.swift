// UserProgress.swift
// ExposurePal

import Foundation
import SwiftData

/// SwiftData model for tracking user progress
@Model
final class UserProgress {
    var totalXP: Int = 0
    var currentLevel: Int = 1
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastMissionDate: Date?
    var streakFreezes: Int = 3 // Start with 3 streak freezes
    var totalMissionsCompleted: Int = 0

    // Category-specific mission counts
    var socialMissionsCompleted: Int = 0
    var outdoorMissionsCompleted: Int = 0
    var crowdedMissionsCompleted: Int = 0
    var transportationMissionsCompleted: Int = 0
    var errandsMissionsCompleted: Int = 0

    init() {}

    /// Get mission count for a specific category
    func missionCount(for category: MissionCategory) -> Int {
        switch category {
        case .social: return socialMissionsCompleted
        case .outdoor: return outdoorMissionsCompleted
        case .crowded: return crowdedMissionsCompleted
        case .transportation: return transportationMissionsCompleted
        case .errands: return errandsMissionsCompleted
        }
    }

    /// Increment mission count for a category
    func incrementMissionCount(for category: MissionCategory) {
        switch category {
        case .social: socialMissionsCompleted += 1
        case .outdoor: outdoorMissionsCompleted += 1
        case .crowded: crowdedMissionsCompleted += 1
        case .transportation: transportationMissionsCompleted += 1
        case .errands: errandsMissionsCompleted += 1
        }
    }
}
