// Logging.swift
// ExposurePal

import Foundation
import os.log

/// Centralized logging for the app
enum Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.example.ExposurePal"

    static let general = os.Logger(subsystem: subsystem, category: "general")
    static let location = os.Logger(subsystem: subsystem, category: "location")
    static let ai = os.Logger(subsystem: subsystem, category: "ai")
    static let gamification = os.Logger(subsystem: subsystem, category: "gamification")
    static let missions = os.Logger(subsystem: subsystem, category: "missions")
}
