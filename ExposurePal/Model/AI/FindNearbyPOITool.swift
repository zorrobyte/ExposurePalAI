// FindNearbyPOITool.swift
// ExposurePal

import Foundation
import FoundationModels

/// Tool that allows the AI to find nearby points of interest
/// Following the FindPointsOfInterestTool.swift pattern
@Observable
final class FindNearbyPOITool: Tool {
    let name = "findNearbyPOI"
    let description = "Finds nearby locations suitable for exposure therapy missions based on category and radius"

    private let locationManager: LocationManager
    private let poiService = POIDiscoveryService()

    @MainActor var lookupHistory: [POILookup] = []

    struct POILookup: Identifiable {
        let id = UUID()
        let category: MissionCategory
        let radiusMeters: Int
        let results: String
        let timestamp: Date
    }

    init(locationManager: LocationManager) {
        self.locationManager = locationManager
    }

    /// Categories available for POI search
    static var categoryDescriptions: String {
        MissionCategory.allCases.map { category in
            "- \(category.rawValue): \(category.searchTerms.joined(separator: ", "))"
        }.joined(separator: "\n")
    }

    @Generable
    struct Arguments: Sendable {
        @Guide(description: "The category of location to search for: social, outdoor, crowded, transportation, or errands")
        let category: MissionCategory

        @Guide(description: "Search radius in meters (100-2000)")
        let radiusMeters: Int
    }

    @MainActor
    func recordLookup(category: MissionCategory, radiusMeters: Int, results: String) {
        lookupHistory.append(POILookup(
            category: category,
            radiusMeters: radiusMeters,
            results: results,
            timestamp: Date()
        ))
    }

    func call(arguments: Arguments) async throws -> String {
        // Get current location
        guard let location = await locationManager.location else {
            return "Unable to determine current location. Please ensure location services are enabled."
        }

        // Clamp radius to reasonable bounds
        let radius = min(max(arguments.radiusMeters, 100), 2000)

        // Search for POIs
        do {
            let pois = try await poiService.searchNearby(
                category: arguments.category,
                near: location,
                radiusMeters: radius
            )

            let result = await poiService.formatPOIsForAI(pois, maxCount: 5)

            await recordLookup(
                category: arguments.category,
                radiusMeters: radius,
                results: result
            )

            if pois.isEmpty {
                return "No \(arguments.category.displayName.lowercased()) locations found within \(radius) meters. Try expanding the search radius or choosing a different category."
            }

            return "Found these \(arguments.category.displayName.lowercased()) locations within \(radius) meters: \(result)"
        } catch {
            return "Error searching for locations: \(error.localizedDescription)"
        }
    }
}
