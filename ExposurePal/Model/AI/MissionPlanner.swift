// MissionPlanner.swift
// ExposurePal

import Foundation
import FoundationModels

/// AI-powered mission generator following the ItineraryPlanner.swift pattern
@Observable
@MainActor
final class MissionPlanner {
    private(set) var suggestion: GeneratedMission.PartiallyGenerated?
    private(set) var isGenerating: Bool = false
    private(set) var error: Error?

    private(set) var poiTool: FindNearbyPOITool
    private var session: LanguageModelSession

    private let userProfile: UserProfile
    private let locationManager: LocationManager

    init(userProfile: UserProfile, locationManager: LocationManager) {
        self.userProfile = userProfile
        self.locationManager = locationManager

        let poiTool = FindNearbyPOITool(locationManager: locationManager)
        self.poiTool = poiTool

        self.session = LanguageModelSession(
            tools: [poiTool],
            instructions: Instructions {
                "You are a supportive exposure therapy assistant helping users gradually face their anxiety triggers."
                "Your role is to generate therapeutic missions that are appropriate for the user's comfort level."

                "Guidelines for mission generation:"
                "- Always be encouraging and supportive in tone"
                "- Missions should have clear, achievable goals"
                "- Tasks should be specific and actionable"
                "- Include a rationale explaining the therapeutic benefit"
                "- Match difficulty to the user's comfort level"

                "Comfort levels:"
                "- Beginner: Focus on observation tasks, minimal interaction required"
                "- Intermediate: Include brief interactions, slightly longer exposure"
                "- Advanced: Longer exposure, more complex social interactions"

                "Available mission categories:"
                FindNearbyPOITool.categoryDescriptions

                "User's selected anxiety categories: \(userProfile.anxietyCategories.map(\.rawValue).joined(separator: ", "))"
                "User's comfort level: \(userProfile.comfortLevel.rawValue)"

                "IMPORTANT: Always use the findNearbyPOI tool to find real, nearby locations for missions."
                "Create missions that target the user's specific anxiety categories when possible."
            }
        )
    }

    /// Generate a mission for the given category and difficulty
    func generateMission(
        category: MissionCategory,
        difficulty: MissionDifficulty
    ) async throws {
        isGenerating = true
        error = nil
        suggestion = nil

        defer { isGenerating = false }

        do {
            let stream = session.streamResponse(
                generating: GeneratedMission.self,
                includeSchemaInPrompt: false,
                options: GenerationOptions(sampling: .greedy)
            ) {
                """
                Generate a \(difficulty.displayName.lowercased()) difficulty \(category.displayName.lowercased()) exposure therapy mission.

                First, use the findNearbyPOI tool to find a suitable \(category.displayName.lowercased()) location within \(userProfile.preferredRadius) meters.

                Then create a mission with:
                - An encouraging, action-oriented title
                - A clear description of what the user will accomplish
                - 2-5 specific, achievable tasks appropriate for \(difficulty.displayName.lowercased()) difficulty
                - A therapeutic rationale explaining why this helps with anxiety

                Remember: The user's comfort level is \(userProfile.comfortLevel.rawValue).
                """

                "Here is an example, but create something unique based on the nearby locations:"
                GeneratedMission.exampleCoffeeShopMission
            }

            for try await partialResponse in stream {
                suggestion = partialResponse.content
            }
        } catch {
            self.error = error
            throw error
        }
    }

    /// Generate a personalized daily challenge
    func generateDailyChallenge() async throws {
        isGenerating = true
        error = nil
        suggestion = nil

        defer { isGenerating = false }

        // Pick a random category from user's preferences, or any if none set
        let categories = userProfile.anxietyCategories.isEmpty
            ? MissionCategory.allCases
            : Array(userProfile.anxietyCategories)

        let category = categories.randomElement() ?? .social

        // Determine difficulty based on comfort level
        let difficulty: MissionDifficulty
        switch userProfile.comfortLevel {
        case .beginner: difficulty = .easy
        case .intermediate: difficulty = .moderate
        case .advanced: difficulty = .challenging
        }

        do {
            let stream = session.streamResponse(
                generating: GeneratedMission.self,
                includeSchemaInPrompt: false,
                options: GenerationOptions(sampling: .greedy)
            ) {
                """
                Generate today's daily challenge - a \(difficulty.displayName.lowercased()) \(category.displayName.lowercased()) mission.

                Use the findNearbyPOI tool to find a real location nearby.

                Make this feel special as a daily challenge:
                - Give it an exciting, motivating title
                - The tasks should be achievable in under 30 minutes
                - Include a compelling rationale about why completing daily challenges builds resilience

                User comfort level: \(userProfile.comfortLevel.rawValue)
                """

                "Here is an example, but create something unique:"
                GeneratedMission.exampleCoffeeShopMission
            }

            for try await partialResponse in stream {
                suggestion = partialResponse.content
            }
        } catch {
            self.error = error
            throw error
        }
    }

    /// Get the final generated mission as a Mission object
    /// Returns nil if generation is incomplete
    func getFinalMission() -> Mission? {
        guard let suggestion = suggestion else { return nil }

        // Check if all required fields are present
        guard let title = suggestion.title,
              let description = suggestion.description,
              let difficulty = suggestion.difficulty,
              let category = suggestion.category,
              let tasks = suggestion.tasks,
              let rationale = suggestion.rationale else {
            return nil
        }

        // Convert tasks
        let missionTasks = tasks.compactMap { partialTask -> MissionTask? in
            guard let taskTitle = partialTask.title,
                  let taskDescription = partialTask.description else {
                return nil
            }
            return MissionTask(title: taskTitle, description: taskDescription)
        }

        guard !missionTasks.isEmpty else { return nil }

        return Mission(
            title: title,
            description: description,
            difficulty: difficulty,
            category: category,
            tasks: missionTasks,
            rationale: rationale,
            targetPOI: suggestion.targetPOI
        )
    }

    /// Prewarm the session for faster response
    func prewarm() {
        session.prewarm()
    }

    /// Reset the session for a new conversation
    func reset() {
        suggestion = nil
        error = nil
        poiTool = FindNearbyPOITool(locationManager: locationManager)

        session = LanguageModelSession(
            tools: [poiTool],
            instructions: Instructions {
                "You are a supportive exposure therapy assistant helping users gradually face their anxiety triggers."
                "Your role is to generate therapeutic missions that are appropriate for the user's comfort level."
                "Always use the findNearbyPOI tool to find real, nearby locations."
            }
        )
    }
}
