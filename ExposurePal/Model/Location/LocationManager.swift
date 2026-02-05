// LocationManager.swift
// ExposurePal

import Foundation
import CoreLocation
import MapKit

/// CLLocationManager wrapper with @Observable
@Observable
@MainActor
final class LocationManager: NSObject {
    static let shared = LocationManager()

    // MARK: - Published State
    private(set) var location: CLLocation?
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    private(set) var isUpdatingLocation: Bool = false
    private(set) var locationError: Error?

    // MARK: - Geofencing
    private(set) var isInGeofence: Bool = false
    private var activeGeofenceRegion: CLCircularRegion?

    // MARK: - Private
    private let locationManager = CLLocationManager()

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10 // Update every 10 meters
        authorizationStatus = locationManager.authorizationStatus
    }

    // MARK: - Authorization

    func requestAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    // MARK: - Location Updates

    func startUpdatingLocation() {
        guard isAuthorized else {
            requestAuthorization()
            return
        }

        isUpdatingLocation = true
        locationError = nil
        locationManager.startUpdatingLocation()
    }

    func stopUpdatingLocation() {
        isUpdatingLocation = false
        locationManager.stopUpdatingLocation()
    }

    // MARK: - Geofencing

    /// Set up geofence around a target location
    func setupGeofence(at coordinate: CLLocationCoordinate2D, radius: CLLocationDistance = 30) {
        // Remove existing geofence
        removeGeofence()

        let region = CLCircularRegion(
            center: coordinate,
            radius: radius,
            identifier: "MissionTarget"
        )
        region.notifyOnEntry = true
        region.notifyOnExit = true

        activeGeofenceRegion = region

        if CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) {
            locationManager.startMonitoring(for: region)
        }

        // Also check if already inside
        if let currentLocation = location {
            isInGeofence = region.contains(currentLocation.coordinate)
        }
    }

    func removeGeofence() {
        if let region = activeGeofenceRegion {
            locationManager.stopMonitoring(for: region)
            activeGeofenceRegion = nil
            isInGeofence = false
        }
    }

    // MARK: - Distance Calculation

    /// Calculate distance from current location to a coordinate
    func distanceTo(_ coordinate: CLLocationCoordinate2D) -> CLLocationDistance? {
        guard let location = location else { return nil }

        let targetLocation = CLLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )

        return location.distance(from: targetLocation)
    }

    /// Format distance for display
    func formattedDistance(to coordinate: CLLocationCoordinate2D) -> String? {
        guard let distance = distanceTo(coordinate) else { return nil }

        if distance < 1000 {
            return String(format: "%.0f m", distance)
        } else {
            return String(format: "%.1f km", distance / 1000)
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let newLocation = locations.last else { return }

        Task { @MainActor in
            self.location = newLocation
            self.locationError = nil

            // Check geofence manually for immediate updates
            if let region = self.activeGeofenceRegion {
                self.isInGeofence = region.contains(newLocation.coordinate)
            }
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        Task { @MainActor in
            self.locationError = error
            print("Location error: \(error.localizedDescription)")
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let newStatus = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = newStatus

            if self.isAuthorized && self.isUpdatingLocation {
                self.locationManager.startUpdatingLocation()
            }
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didEnterRegion region: CLRegion
    ) {
        let regionId = region.identifier
        Task { @MainActor in
            if regionId == "MissionTarget" {
                self.isInGeofence = true
            }
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didExitRegion region: CLRegion
    ) {
        let regionId = region.identifier
        Task { @MainActor in
            if regionId == "MissionTarget" {
                self.isInGeofence = false
            }
        }
    }
}
