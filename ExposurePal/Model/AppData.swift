// AppData.swift
// ExposurePal

import Foundation
import SwiftUI

/// Central app state singleton following the ModelData.swift pattern
@Observable
@MainActor
final class AppData {
    static let shared = AppData()

    // MARK: - User State
    // Use stored property so @Observable can track changes
    var hasCompletedOnboarding: Bool = false {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }

    var userProfile: UserProfile = UserProfile()

    // MARK: - Active Mission State
    var activeMission: Mission?
    var activeMissionState: MissionState = .inactive

    // MARK: - Daily Challenge
    var dailyChallenge: Mission?
    var lastDailyChallengeDate: Date?

    // MARK: - Static Data
    nonisolated static let defaultMissions: [Mission] = loadDefaultMissions()
    nonisolated static let achievements: [Achievement] = loadAchievements()

    private init() {
        // Load saved state from UserDefaults
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }

    // MARK: - Mission State Machine
    enum MissionState: Equatable {
        case inactive
        case navigating
        case arrived
        case completingTasks
        case completed
    }

    // MARK: - Static Loaders
    nonisolated static func loadDefaultMissions() -> [Mission] {
        // Fallback missions when AI is unavailable
        return [
            Mission(
                id: UUID(),
                title: "Coffee Shop Explorer",
                description: "Visit a local coffee shop and order a drink",
                difficulty: .easy,
                category: .social,
                tasks: [
                    MissionTask(id: UUID(), title: "Enter the coffee shop", description: "Walk through the door and look around"),
                    MissionTask(id: UUID(), title: "Order a drink", description: "Approach the counter and place an order"),
                    MissionTask(id: UUID(), title: "Wait for your order", description: "Find a comfortable spot to wait")
                ],
                rationale: "Coffee shops provide a low-pressure social environment to practice being around others.",
                targetPOI: nil
            ),
            Mission(
                id: UUID(),
                title: "Park Bench Meditation",
                description: "Spend 10 minutes sitting on a bench in a public park",
                difficulty: .easy,
                category: .outdoor,
                tasks: [
                    MissionTask(id: UUID(), title: "Find a bench", description: "Choose a bench in a visible area"),
                    MissionTask(id: UUID(), title: "Sit for 5 minutes", description: "Focus on your breathing and surroundings"),
                    MissionTask(id: UUID(), title: "Observe others", description: "Notice people passing by without engaging")
                ],
                rationale: "Being in open spaces helps build tolerance for public settings.",
                targetPOI: nil
            ),
            Mission(
                id: UUID(),
                title: "Grocery Store Quick Trip",
                description: "Buy 3 items from a grocery store",
                difficulty: .moderate,
                category: .errands,
                tasks: [
                    MissionTask(id: UUID(), title: "Enter the store", description: "Walk in and grab a basket"),
                    MissionTask(id: UUID(), title: "Find 3 items", description: "Navigate the aisles to locate your items"),
                    MissionTask(id: UUID(), title: "Check out", description: "Wait in line and complete your purchase")
                ],
                rationale: "Grocery stores combine multiple exposure elements: crowds, waiting, and social interaction.",
                targetPOI: nil
            ),
            Mission(
                id: UUID(),
                title: "Bus Ride Adventure",
                description: "Take a short bus ride to a nearby stop",
                difficulty: .moderate,
                category: .transportation,
                tasks: [
                    MissionTask(id: UUID(), title: "Wait at the stop", description: "Stand or sit at the bus stop"),
                    MissionTask(id: UUID(), title: "Board the bus", description: "Pay fare and find a seat"),
                    MissionTask(id: UUID(), title: "Ride for 2+ stops", description: "Stay on for at least two stops before exiting")
                ],
                rationale: "Public transportation exposes you to enclosed spaces with strangers.",
                targetPOI: nil
            ),
            Mission(
                id: UUID(),
                title: "Mall Walker",
                description: "Walk through a shopping mall for 15 minutes",
                difficulty: .challenging,
                category: .crowded,
                tasks: [
                    MissionTask(id: UUID(), title: "Enter the mall", description: "Walk through the main entrance"),
                    MissionTask(id: UUID(), title: "Walk past 5 stores", description: "Stroll through the mall observing storefronts"),
                    MissionTask(id: UUID(), title: "Sit in the food court", description: "Find a seat in the busy food court area"),
                    MissionTask(id: UUID(), title: "Exit calmly", description: "Leave the mall at your own pace")
                ],
                rationale: "Malls provide controlled exposure to crowded, stimulating environments.",
                targetPOI: nil
            )
        ]
    }

    nonisolated static func loadAchievements() -> [Achievement] {
        return [
            Achievement(
                id: "first_steps",
                title: "First Steps",
                description: "Complete your first mission",
                iconName: "figure.walk",
                requirement: .missionsCompleted(1),
                xpReward: 25
            ),
            Achievement(
                id: "week_warrior",
                title: "Week Warrior",
                description: "Maintain a 7-day streak",
                iconName: "flame.fill",
                requirement: .streakDays(7),
                xpReward: 100
            ),
            Achievement(
                id: "century_club",
                title: "Century Club",
                description: "Earn 100 XP in a single mission",
                iconName: "star.circle.fill",
                requirement: .singleMissionXP(100),
                xpReward: 50
            ),
            Achievement(
                id: "social_butterfly",
                title: "Social Butterfly",
                description: "Complete 10 social missions",
                iconName: "person.2.fill",
                requirement: .categoryMissions(.social, 10),
                xpReward: 75
            ),
            Achievement(
                id: "outdoor_explorer",
                title: "Outdoor Explorer",
                description: "Complete 10 outdoor missions",
                iconName: "sun.max.fill",
                requirement: .categoryMissions(.outdoor, 10),
                xpReward: 75
            ),
            Achievement(
                id: "crowd_surfer",
                title: "Crowd Surfer",
                description: "Complete 10 crowded area missions",
                iconName: "person.3.fill",
                requirement: .categoryMissions(.crowded, 10),
                xpReward: 75
            ),
            Achievement(
                id: "road_warrior",
                title: "Road Warrior",
                description: "Complete 10 transportation missions",
                iconName: "bus.fill",
                requirement: .categoryMissions(.transportation, 10),
                xpReward: 75
            ),
            Achievement(
                id: "errand_master",
                title: "Errand Master",
                description: "Complete 10 errand missions",
                iconName: "bag.fill",
                requirement: .categoryMissions(.errands, 10),
                xpReward: 75
            ),
            Achievement(
                id: "anxiety_crusher",
                title: "Anxiety Crusher",
                description: "Reduce SUDS by 5+ points in a mission",
                iconName: "arrow.down.circle.fill",
                requirement: .sudsReduction(5),
                xpReward: 50
            ),
            Achievement(
                id: "month_master",
                title: "Month Master",
                description: "Maintain a 30-day streak",
                iconName: "calendar",
                requirement: .streakDays(30),
                xpReward: 250
            ),
            Achievement(
                id: "level_5",
                title: "Rising Champion",
                description: "Reach Level 5",
                iconName: "trophy.fill",
                requirement: .reachLevel(5),
                xpReward: 100
            ),
            Achievement(
                id: "level_10",
                title: "Master Therapist",
                description: "Reach Level 10",
                iconName: "crown.fill",
                requirement: .reachLevel(10),
                xpReward: 250
            )
        ]
    }
}

/// User profile for personalization
struct UserProfile: Codable, Equatable {
    var anxietyCategories: Set<MissionCategory> = []
    var comfortLevel: ComfortLevel = .beginner
    var preferredRadius: Int = 1000 // meters

    enum ComfortLevel: String, Codable, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
    }
}
