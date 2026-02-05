// POIDiscoveryService.swift
// ExposurePal

import Foundation
import MapKit
import CoreLocation

/// Service for discovering nearby POIs using MapKit
actor POIDiscoveryService {
    /// Search for POIs near a location
    func searchNearby(
        category: MissionCategory,
        near location: CLLocation,
        radiusMeters: Int = 1000
    ) async throws -> [POI] {
        var allPOIs: [POI] = []

        // Search for each term in the category
        for searchTerm in category.searchTerms {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = searchTerm
            request.region = MKCoordinateRegion(
                center: location.coordinate,
                latitudinalMeters: Double(radiusMeters * 2),
                longitudinalMeters: Double(radiusMeters * 2)
            )

            let search = MKLocalSearch(request: request)

            do {
                let response = try await search.start()

                let pois = response.mapItems
                    .filter { mapItem in
                        // Filter by actual distance
                        let itemLocation = CLLocation(
                            latitude: mapItem.placemark.coordinate.latitude,
                            longitude: mapItem.placemark.coordinate.longitude
                        )
                        return location.distance(from: itemLocation) <= Double(radiusMeters)
                    }
                    .map { POI(mapItem: $0, category: category, userLocation: location) }

                allPOIs.append(contentsOf: pois)
            } catch {
                // Continue with other search terms if one fails
                print("Search failed for '\(searchTerm)': \(error.localizedDescription)")
            }
        }

        // Remove duplicates and sort by distance
        let uniquePOIs = Array(Set(allPOIs))
        return uniquePOIs.sorted { ($0.distance ?? .infinity) < ($1.distance ?? .infinity) }
    }

    /// Search for a specific type of POI
    func searchSpecific(
        query: String,
        near location: CLLocation,
        radiusMeters: Int = 1000
    ) async throws -> [POI] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: Double(radiusMeters * 2),
            longitudinalMeters: Double(radiusMeters * 2)
        )

        let search = MKLocalSearch(request: request)
        let response = try await search.start()

        // Determine category from query
        let category = categoryFromQuery(query)

        return response.mapItems
            .filter { mapItem in
                let itemLocation = CLLocation(
                    latitude: mapItem.placemark.coordinate.latitude,
                    longitude: mapItem.placemark.coordinate.longitude
                )
                return location.distance(from: itemLocation) <= Double(radiusMeters)
            }
            .map { POI(mapItem: $0, category: category, userLocation: location) }
            .sorted { ($0.distance ?? .infinity) < ($1.distance ?? .infinity) }
    }

    /// Infer category from search query
    private func categoryFromQuery(_ query: String) -> MissionCategory {
        let lowercased = query.lowercased()

        for category in MissionCategory.allCases {
            for term in category.searchTerms {
                if lowercased.contains(term.lowercased()) {
                    return category
                }
            }
        }

        return .errands // Default category
    }

    /// Format POI results for AI tool response
    func formatPOIsForAI(_ pois: [POI], maxCount: Int = 5) -> String {
        if pois.isEmpty {
            return "No locations found nearby."
        }

        let limited = Array(pois.prefix(maxCount))
        let descriptions = limited.map { poi in
            var desc = poi.name
            if let distance = poi.formattedDistance {
                desc += " (\(distance))"
            }
            if let address = poi.address {
                desc += " - \(address)"
            }
            return desc
        }

        return descriptions.joined(separator: "; ")
    }
}
