// MissionTask.swift
// ExposurePal

import Foundation

/// Full task model with ID for app use
struct MissionTask: Equatable, Identifiable, Sendable {
    let id: UUID
    let title: String
    let description: String

    /// Track completion during active mission
    var isCompleted: Bool = false

    /// Create from AI-generated content
    init(from generated: GeneratedTask) {
        self.id = UUID()
        self.title = generated.title
        self.description = generated.description
        self.isCompleted = false
    }

    /// Direct initialization
    init(id: UUID = UUID(), title: String, description: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
    }
}
