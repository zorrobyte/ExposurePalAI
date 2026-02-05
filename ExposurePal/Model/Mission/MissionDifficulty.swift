// MissionDifficulty.swift
// ExposurePal

import Foundation
import FoundationModels
import SwiftUI

/// Mission difficulty levels
@Generable
enum MissionDifficulty: String, CaseIterable, Sendable, Codable {
    case easy
    case moderate
    case challenging

    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .moderate: return "Moderate"
        case .challenging: return "Challenging"
        }
    }

    var color: Color {
        switch self {
        case .easy: return .green
        case .moderate: return .orange
        case .challenging: return .red
        }
    }

    var baseXP: Int {
        switch self {
        case .easy: return 15
        case .moderate: return 25
        case .challenging: return 40
        }
    }

    var iconName: String {
        switch self {
        case .easy: return "leaf.fill"
        case .moderate: return "flame.fill"
        case .challenging: return "bolt.fill"
        }
    }
}

/// Mission categories for exposure therapy
@Generable
enum MissionCategory: String, CaseIterable, Sendable, Codable {
    case social
    case outdoor
    case crowded
    case transportation
    case errands

    var displayName: String {
        switch self {
        case .social: return "Social"
        case .outdoor: return "Outdoor"
        case .crowded: return "Crowded"
        case .transportation: return "Transportation"
        case .errands: return "Errands"
        }
    }

    var iconName: String {
        switch self {
        case .social: return "person.2.fill"
        case .outdoor: return "sun.max.fill"
        case .crowded: return "person.3.fill"
        case .transportation: return "bus.fill"
        case .errands: return "bag.fill"
        }
    }

    var color: Color {
        switch self {
        case .social: return .blue
        case .outdoor: return .green
        case .crowded: return .purple
        case .transportation: return .orange
        case .errands: return .pink
        }
    }

    /// MapKit search query terms for this category
    var searchTerms: [String] {
        switch self {
        case .social:
            return ["coffee shop", "cafe", "restaurant", "bar", "library"]
        case .outdoor:
            return ["park", "trail", "beach", "garden", "plaza"]
        case .crowded:
            return ["shopping mall", "supermarket", "market", "stadium", "convention center"]
        case .transportation:
            return ["bus stop", "train station", "subway", "airport", "ferry terminal"]
        case .errands:
            return ["grocery store", "pharmacy", "post office", "bank", "dry cleaner"]
        }
    }
}
