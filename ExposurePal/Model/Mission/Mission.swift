// Mission.swift
// ExposurePal

import Foundation
import FoundationModels

/// AI-generatable mission content (no UUID since it can't be partially generated)
@Generable
struct GeneratedMission: Equatable, Sendable {
    @Guide(description: "An encouraging, action-oriented mission title")
    let title: String

    @Guide(description: "What the user will accomplish during this mission")
    let description: String

    let difficulty: MissionDifficulty

    let category: MissionCategory

    @Guide(description: "Step-by-step tasks to complete the mission")
    @Guide(.count(2...5))
    let tasks: [GeneratedTask]

    @Guide(description: "Therapeutic rationale explaining how this mission helps with anxiety")
    let rationale: String

    @Guide(description: "Target location name for the mission")
    let targetPOI: String?
}

/// AI-generatable task content
@Generable
struct GeneratedTask: Equatable, Sendable {
    @Guide(description: "Clear, actionable task title")
    let title: String

    @Guide(description: "Detailed description of what to do")
    let description: String
}

/// Full mission model with ID for app use
struct Mission: Equatable, Identifiable, Sendable {
    let id: UUID
    let title: String
    let description: String
    let difficulty: MissionDifficulty
    let category: MissionCategory
    let tasks: [MissionTask]
    let rationale: String
    let targetPOI: String?

    /// Create from AI-generated content
    init(from generated: GeneratedMission) {
        self.id = UUID()
        self.title = generated.title
        self.description = generated.description
        self.difficulty = generated.difficulty
        self.category = generated.category
        self.tasks = generated.tasks.map { MissionTask(from: $0) }
        self.rationale = generated.rationale
        self.targetPOI = generated.targetPOI
    }

    /// Direct initialization for static missions
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        difficulty: MissionDifficulty,
        category: MissionCategory,
        tasks: [MissionTask],
        rationale: String,
        targetPOI: String?
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.difficulty = difficulty
        self.category = category
        self.tasks = tasks
        self.rationale = rationale
        self.targetPOI = targetPOI
    }
}

/// Example mission for AI generation context
extension GeneratedMission {
    static let exampleCoffeeShopMission = GeneratedMission(
        title: "Cozy Coffee Connection",
        description: "Visit a local coffee shop, order a drink, and spend 10 minutes enjoying the atmosphere",
        difficulty: .easy,
        category: .social,
        tasks: [
            GeneratedTask(title: "Enter the shop", description: "Walk through the door confidently"),
            GeneratedTask(title: "Order a drink", description: "Approach the counter and place your order"),
            GeneratedTask(title: "Find a seat", description: "Choose a comfortable spot to sit"),
            GeneratedTask(title: "Stay for 10 minutes", description: "Enjoy your drink and observe the surroundings")
        ],
        rationale: "Coffee shops provide a warm, low-pressure environment to practice being around others while having a clear purpose for being there.",
        targetPOI: "Starbucks"
    )
}

/// Example for easy reference in views
extension Mission {
    static let exampleCoffeeShopMission = Mission(from: GeneratedMission.exampleCoffeeShopMission)
}
