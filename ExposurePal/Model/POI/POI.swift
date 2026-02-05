// POI.swift
// ExposurePal

import Foundation
import CoreLocation
import MapKit

/// Point of Interest discovered via MapKit
struct POI: Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let category: MissionCategory
    let coordinate: CLLocationCoordinate2D
    let address: String?
    let distance: CLLocationDistance? // Distance from user in meters

    init(
        id: UUID = UUID(),
        name: String,
        category: MissionCategory,
        coordinate: CLLocationCoordinate2D,
        address: String? = nil,
        distance: CLLocationDistance? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.coordinate = coordinate
        self.address = address
        self.distance = distance
    }

    /// Create from MKMapItem
    init(mapItem: MKMapItem, category: MissionCategory, userLocation: CLLocation?) {
        self.id = UUID()
        self.name = mapItem.name ?? "Unknown Location"
        self.category = category
        self.coordinate = mapItem.placemark.coordinate
        self.address = mapItem.placemark.formattedAddress

        if let userLocation = userLocation {
            let poiLocation = CLLocation(
                latitude: mapItem.placemark.coordinate.latitude,
                longitude: mapItem.placemark.coordinate.longitude
            )
            self.distance = userLocation.distance(from: poiLocation)
        } else {
            self.distance = nil
        }
    }

    static func == (lhs: POI, rhs: POI) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    /// Formatted distance string
    var formattedDistance: String? {
        guard let distance = distance else { return nil }

        if distance < 1000 {
            return String(format: "%.0fm away", distance)
        } else {
            return String(format: "%.1fkm away", distance / 1000)
        }
    }
}

// MARK: - MKPlacemark Extension

extension MKPlacemark {
    var formattedAddress: String? {
        var components: [String] = []

        if let streetNumber = subThoroughfare {
            components.append(streetNumber)
        }
        if let street = thoroughfare {
            components.append(street)
        }
        if let city = locality {
            components.append(city)
        }

        return components.isEmpty ? nil : components.joined(separator: " ")
    }
}
