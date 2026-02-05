// EncouragementGenerator.swift
// ExposurePal

import Foundation
import FoundationModels

/// Generates encouraging messages using on-device AI or fallback
@Observable
@MainActor
final class EncouragementGenerator {
    private(set) var message: String?
    private(set) var isGenerating: Bool = false

    private var session: LanguageModelSession?

    init() {
        // Only create session if AI is available
        if SystemLanguageModel.default.availability == .available {
            session = LanguageModelSession(
                instructions: Instructions {
                    "You are a warm, supportive exposure therapy companion."
                    "Generate brief, encouraging messages (1-2 sentences) that:"
                    "- Acknowledge the user's effort and courage"
                    "- Are specific to the context provided"
                    "- Use a friendly, conversational tone"
                    "- Focus on progress, not perfection"
                    "Never be dismissive of anxiety or use toxic positivity."
                }
            )
        }
    }

    /// Generate encouragement for starting a mission
    func generateStartMessage(mission: Mission) async {
        guard let session = session else {
            message = fallbackStartMessage(difficulty: mission.difficulty)
            return
        }

        isGenerating = true
        defer { isGenerating = false }

        do {
            let response = try await session.respond(to: """
                Generate a brief encouraging message for someone about to start a \(mission.difficulty.displayName.lowercased()) exposure therapy mission called "\(mission.title)".
                Keep it to 1-2 sentences.
                """)
            message = response.content
        } catch {
            message = fallbackStartMessage(difficulty: mission.difficulty)
        }
    }

    /// Generate encouragement for completing a mission
    func generateCompletionMessage(
        mission: Mission,
        sudsReduction: Int
    ) async {
        guard let session = session else {
            message = fallbackCompletionMessage(sudsReduction: sudsReduction)
            return
        }

        isGenerating = true
        defer { isGenerating = false }

        let sudsContext = sudsReduction > 0
            ? "Their anxiety decreased by \(sudsReduction) points during the mission."
            : sudsReduction < 0
                ? "Their anxiety increased slightly, but they still completed the mission."
                : "Their anxiety stayed about the same, showing great stability."

        do {
            let response = try await session.respond(to: """
                Generate a celebratory message for someone who just completed a \(mission.difficulty.displayName.lowercased()) exposure therapy mission called "\(mission.title)".
                \(sudsContext)
                Keep it to 1-2 sentences. Be warm and proud of their accomplishment.
                """)
            message = response.content
        } catch {
            message = fallbackCompletionMessage(sudsReduction: sudsReduction)
        }
    }

    /// Generate encouragement for maintaining a streak
    func generateStreakMessage(days: Int) async {
        guard let session = session else {
            message = fallbackStreakMessage(days: days)
            return
        }

        isGenerating = true
        defer { isGenerating = false }

        do {
            let response = try await session.respond(to: """
                Generate a brief congratulatory message for maintaining a \(days)-day exposure therapy streak.
                Keep it to 1 sentence. Make them feel proud of their consistency.
                """)
            message = response.content
        } catch {
            message = fallbackStreakMessage(days: days)
        }
    }

    // MARK: - Fallback Messages

    private static let startMessages: [MissionDifficulty: [String]] = [
        .easy: [
            "You've got this! Every small step forward is progress.",
            "Taking that first step takes real courage. I believe in you!",
            "This is your moment. You're stronger than you know."
        ],
        .moderate: [
            "Stepping up to a new challenge - that's real growth!",
            "You're ready for this. Trust in all the work you've done.",
            "Challenge accepted! Your courage is inspiring."
        ],
        .challenging: [
            "Wow, taking on a challenge! Your bravery is incredible.",
            "You've come so far to be ready for this. Go show it what you've got!",
            "Facing the tough ones head-on - that's champion behavior!"
        ]
    ]

    private static let completionMessages: [String] = [
        "You did it! That took real courage.",
        "Mission accomplished! Be proud of yourself.",
        "Amazing work! You faced your fears and came out stronger.",
        "Incredible! Each mission makes you more resilient.",
        "You should be so proud! That was no small feat."
    ]

    private static let streakMessages: [String] = [
        "day streak! Consistency is building your strength.",
        "days of showing up for yourself. That's powerful!",
        "days strong! You're building unstoppable momentum."
    ]

    private func fallbackStartMessage(difficulty: MissionDifficulty) -> String {
        Self.startMessages[difficulty]?.randomElement() ?? "You've got this!"
    }

    private func fallbackCompletionMessage(sudsReduction: Int) -> String {
        var base = Self.completionMessages.randomElement() ?? "Great job!"
        if sudsReduction > 0 {
            base += " Your anxiety dropped by \(sudsReduction) points!"
        }
        return base
    }

    private func fallbackStreakMessage(days: Int) -> String {
        let suffix = Self.streakMessages.randomElement() ?? "days! Keep it up!"
        return "\(days) \(suffix)"
    }
}
