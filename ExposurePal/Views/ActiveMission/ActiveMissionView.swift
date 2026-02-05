// ActiveMissionView.swift
// ExposurePal

import SwiftUI
import MapKit

struct ActiveMissionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppData.self) private var appData
    @Environment(LocationManager.self) private var locationManager
    @Environment(GamificationManager.self) private var gamificationManager

    let mission: Mission
    var onMissionCompleted: (() -> Void)?

    @State private var tracker: ActiveMissionTracker?
    @State private var showSUDSRating = true
    @State private var isPreSUDS = true
    @State private var showCelebration = false
    @State private var completionResult: MissionCompletionResult?
    @State private var encouragementGenerator = EncouragementGenerator()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showSUDSRating {
                    SUDSRatingView(
                        rating: isPreSUDS ? Binding(
                            get: { tracker?.preSUDS ?? 5 },
                            set: { tracker?.preSUDS = $0 }
                        ) : Binding(
                            get: { tracker?.postSUDS ?? 5 },
                            set: { tracker?.postSUDS = $0 }
                        ),
                        isPreMission: isPreSUDS,
                        onSubmit: {
                            if isPreSUDS {
                                showSUDSRating = false
                                startNavigation()
                            } else {
                                completeMission()
                            }
                        }
                    )
                } else if let tracker = tracker {
                    missionContent(tracker: tracker)
                }
            }
            .navigationTitle(mission.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        tracker?.cancelMission()
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $showCelebration) {
                CelebrationView(
                    mission: mission,
                    result: completionResult,
                    onDismiss: {
                        onMissionCompleted?()
                        dismiss()
                    }
                )
            }
        }
        .onAppear {
            setupTracker()
        }
    }

    @ViewBuilder
    private func missionContent(tracker: ActiveMissionTracker) -> some View {
        switch tracker.state {
        case .navigating:
            navigationView(tracker: tracker)
        case .arrived, .completingTasks:
            TaskChecklistView(
                mission: mission,
                tracker: tracker,
                onComplete: {
                    showSUDSRating = true
                    isPreSUDS = false
                }
            )
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private func navigationView(tracker: ActiveMissionTracker) -> some View {
        VStack(spacing: 0) {
            // Map
            if let poi = tracker.targetPOI {
                MissionMapView(
                    targetCoordinate: poi.coordinate,
                    targetName: poi.name
                )
                .frame(height: 300)
            }

            // Navigation Info
            VStack(spacing: 16) {
                if let distance = tracker.formattedDistanceToTarget {
                    VStack(spacing: 4) {
                        Text(distance)
                            .font(.system(size: 48, weight: .bold, design: .rounded))

                        Text("to destination")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                if let poi = tracker.targetPOI {
                    Text(poi.name)
                        .font(.headline)

                    if let address = poi.address {
                        Text(address)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                // Encouragement
                if let message = encouragementGenerator.message {
                    Text(message)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Spacer()

                // Manual arrival button
                Button {
                    tracker.markArrived()
                } label: {
                    Text("I've Arrived")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
        .task {
            await encouragementGenerator.generateStartMessage(mission: mission)
        }
    }

    // MARK: - Setup

    private func setupTracker() {
        tracker = ActiveMissionTracker(locationManager: locationManager)
    }

    private func startNavigation() {
        // For now, start without a specific POI (use mission's target)
        tracker?.startMission(mission, targetPOI: nil)
        locationManager.startUpdatingLocation()
    }

    private func completeMission() {
        guard let tracker = tracker else { return }

        let result = gamificationManager.completeMission(
            mission: mission,
            preSUDS: tracker.preSUDS,
            postSUDS: tracker.postSUDS,
            tasksCompleted: tracker.completedTaskCount,
            isDailyChallenge: appData.dailyChallenge?.id == mission.id
        )

        completionResult = result
        tracker.completeMission()
        showSUDSRating = false
        showCelebration = true
    }
}

#Preview {
    ActiveMissionView(mission: Mission.exampleCoffeeShopMission, onMissionCompleted: nil)
        .environment(AppData.shared)
        .environment(LocationManager.shared)
        .environment(GamificationManager())
}
