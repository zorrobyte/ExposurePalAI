// MissionDetailView.swift
// ExposurePal

import SwiftUI
import MapKit

struct MissionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppData.self) private var appData
    @Environment(LocationManager.self) private var locationManager

    let mission: Mission

    @State private var showActiveMission = false
    @State private var missionWasCompleted = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    headerSection

                    // Description
                    descriptionSection

                    // Tasks Preview
                    tasksSection

                    // Therapeutic Rationale
                    rationaleSection

                    // Location (if available)
                    if mission.targetPOI != nil {
                        locationSection
                    }

                    // Start Button
                    startButton
                }
                .padding()
            }
            .navigationTitle("Mission Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $showActiveMission, onDismiss: {
                // If mission was completed, also dismiss this view
                if missionWasCompleted {
                    dismiss()
                }
            }) {
                ActiveMissionView(mission: mission, onMissionCompleted: {
                    missionWasCompleted = true
                })
            }
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: mission.category.iconName)
                    .font(.largeTitle)
                    .foregroundStyle(mission.category.color)

                Spacer()

                DifficultyBadge(difficulty: mission.difficulty)
            }

            Text(mission.title)
                .font(.title.bold())
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("About This Mission", systemImage: "info.circle")
                .font(.headline)

            Text(mission.description)
                .foregroundStyle(.secondary)
        }
        .padding()
        .card()
    }

    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Tasks (\(mission.tasks.count))", systemImage: "checklist")
                .font(.headline)

            ForEach(mission.tasks) { task in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title)
                            .font(.subheadline.weight(.medium))

                        Text(task.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .card()
    }

    private var rationaleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Why This Helps", systemImage: "brain.head.profile")
                .font(.headline)

            Text(mission.rationale)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .card()
    }

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Location", systemImage: "mappin.circle")
                .font(.headline)

            if let poi = mission.targetPOI {
                Text(poi)
                    .font(.subheadline)

                // Mini map preview would go here
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.1))
                    .frame(height: 150)
                    .overlay {
                        Image(systemName: "map")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .padding()
        .card()
    }

    private var startButton: some View {
        Button {
            showActiveMission = true
        } label: {
            HStack {
                Image(systemName: "play.fill")
                Text("Start Mission")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }
}

#Preview {
    MissionDetailView(mission: Mission.exampleCoffeeShopMission)
        .environment(AppData.shared)
        .environment(LocationManager.shared)
}
