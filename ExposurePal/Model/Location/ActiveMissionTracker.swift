// ActiveMissionTracker.swift
// ExposurePal

import Foundation
import CoreLocation

/// Tracks state and progress during an active mission
@Observable
@MainActor
final class ActiveMissionTracker {
    // MARK: - Mission State
    enum State: Equatable {
        case inactive
        case navigating(targetCoordinate: CLLocationCoordinate2D)
        case arrived
        case completingTasks
        case completed

        static func == (lhs: State, rhs: State) -> Bool {
            switch (lhs, rhs) {
            case (.inactive, .inactive): return true
            case (.navigating(let c1), .navigating(let c2)):
                return c1.latitude == c2.latitude && c1.longitude == c2.longitude
            case (.arrived, .arrived): return true
            case (.completingTasks, .completingTasks): return true
            case (.completed, .completed): return true
            default: return false
            }
        }
    }

    // MARK: - Published Properties
    private(set) var state: State = .inactive
    private(set) var currentMission: Mission?
    private(set) var targetPOI: POI?
    private(set) var taskCompletionStatus: [UUID: Bool] = [:]
    private(set) var distanceToTarget: CLLocationDistance?

    // SUDS Ratings
    var preSUDS: Int = 5
    var postSUDS: Int = 5

    // Timing
    private(set) var missionStartTime: Date?
    private(set) var arrivalTime: Date?

    // MARK: - Dependencies
    private let locationManager: LocationManager

    init(locationManager: LocationManager) {
        self.locationManager = locationManager
    }

    // MARK: - Mission Lifecycle

    /// Start a new mission
    func startMission(_ mission: Mission, targetPOI: POI?) {
        self.currentMission = mission
        self.targetPOI = targetPOI
        self.missionStartTime = Date()
        self.arrivalTime = nil
        self.preSUDS = 5
        self.postSUDS = 5

        // Initialize task completion status
        taskCompletionStatus = [:]
        for task in mission.tasks {
            taskCompletionStatus[task.id] = false
        }

        // Set up navigation or skip to tasks if no POI
        if let poi = targetPOI {
            state = .navigating(targetCoordinate: poi.coordinate)
            locationManager.startUpdatingLocation()
            locationManager.setupGeofence(at: poi.coordinate, radius: 30)
        } else {
            state = .completingTasks
        }
    }

    /// Cancel the current mission
    func cancelMission() {
        cleanup()
        state = .inactive
    }

    /// Mark arrival at destination
    func markArrived() {
        guard case .navigating = state else { return }

        arrivalTime = Date()
        state = .arrived
        locationManager.removeGeofence()

        // Transition to tasks after a brief moment
        Task {
            try? await Task.sleep(for: .seconds(1))
            await MainActor.run {
                if self.state == .arrived {
                    self.state = .completingTasks
                }
            }
        }
    }

    /// Toggle task completion
    func toggleTask(_ taskId: UUID) {
        taskCompletionStatus[taskId]?.toggle()
    }

    /// Complete the mission
    func completeMission() {
        state = .completed
        cleanup()
    }

    // MARK: - Computed Properties

    var completedTaskCount: Int {
        taskCompletionStatus.values.filter { $0 }.count
    }

    var totalTaskCount: Int {
        currentMission?.tasks.count ?? 0
    }

    var allTasksCompleted: Bool {
        guard !taskCompletionStatus.isEmpty else { return false }
        return taskCompletionStatus.values.allSatisfy { $0 }
    }

    var missionDuration: TimeInterval? {
        guard let start = missionStartTime else { return nil }
        return Date().timeIntervalSince(start)
    }

    var formattedDuration: String? {
        guard let duration = missionDuration else { return nil }

        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60

        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }

    // MARK: - Location Updates

    /// Update distance to target (call from location updates)
    func updateDistance() {
        guard let poi = targetPOI else {
            distanceToTarget = nil
            return
        }

        distanceToTarget = locationManager.distanceTo(poi.coordinate)

        // Check for arrival via geofence
        if locationManager.isInGeofence && state != .arrived && state != .completingTasks && state != .completed {
            markArrived()
        }
    }

    var formattedDistanceToTarget: String? {
        guard let distance = distanceToTarget else { return nil }

        if distance < 1000 {
            return String(format: "%.0f m", distance)
        } else {
            return String(format: "%.1f km", distance / 1000)
        }
    }

    // MARK: - Helpers

    private func cleanup() {
        locationManager.stopUpdatingLocation()
        locationManager.removeGeofence()
        currentMission = nil
        targetPOI = nil
        taskCompletionStatus = [:]
        missionStartTime = nil
        arrivalTime = nil
        distanceToTarget = nil
    }
}
