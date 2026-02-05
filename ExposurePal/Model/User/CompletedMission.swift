// CompletedMission.swift
// ExposurePal

import Foundation
import SwiftData

/// SwiftData model for completed mission history
@Model
final class CompletedMission {
    var missionId: UUID
    var title: String
    var missionDescription: String
    var difficulty: String // Store as string for SwiftData compatibility
    var category: String
    var completedAt: Date
    var preSUDS: Int // Pre-mission anxiety rating (0-10)
    var postSUDS: Int // Post-mission anxiety rating (0-10)
    var xpEarned: Int
    var tasksCompleted: Int
    var totalTasks: Int
    var locationName: String?

    init(
        missionId: UUID,
        title: String,
        missionDescription: String,
        difficulty: MissionDifficulty,
        category: MissionCategory,
        completedAt: Date = Date(),
        preSUDS: Int,
        postSUDS: Int,
        xpEarned: Int,
        tasksCompleted: Int,
        totalTasks: Int,
        locationName: String? = nil
    ) {
        self.missionId = missionId
        self.title = title
        self.missionDescription = missionDescription
        self.difficulty = difficulty.rawValue
        self.category = category.rawValue
        self.completedAt = completedAt
        self.preSUDS = preSUDS
        self.postSUDS = postSUDS
        self.xpEarned = xpEarned
        self.tasksCompleted = tasksCompleted
        self.totalTasks = totalTasks
        self.locationName = locationName
    }

    var difficultyEnum: MissionDifficulty {
        MissionDifficulty(rawValue: difficulty) ?? .easy
    }

    var categoryEnum: MissionCategory {
        MissionCategory(rawValue: category) ?? .social
    }

    /// SUDS improvement (positive means anxiety decreased)
    var sudsImprovement: Int {
        preSUDS - postSUDS
    }

    /// Whether user experienced anxiety reduction
    var hadAnxietyReduction: Bool {
        sudsImprovement > 0
    }
}
