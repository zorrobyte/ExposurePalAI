// TaskChecklistView.swift
// ExposurePal

import SwiftUI

struct TaskChecklistView: View {
    let mission: Mission
    var tracker: ActiveMissionTracker
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Progress header
            progressHeader

            Divider()

            // Task list
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(mission.tasks) { task in
                        TaskRow(
                            task: task,
                            isCompleted: tracker.taskCompletionStatus[task.id] ?? false,
                            onToggle: {
                                tracker.toggleTask(task.id)
                            }
                        )
                    }
                }
                .padding()
            }

            Divider()

            // Complete button
            VStack(spacing: 12) {
                if !tracker.allTasksCompleted {
                    Text("Complete all tasks to finish the mission")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Button {
                    onComplete()
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Complete Mission")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!tracker.allTasksCompleted)
            }
            .padding()
        }
    }

    private var progressHeader: some View {
        VStack(spacing: 8) {
            // Arrived indicator
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("You've arrived!")
                    .font(.headline)
            }

            // Task progress
            HStack {
                Text("\(tracker.completedTaskCount) of \(tracker.totalTaskCount) tasks")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                if let duration = tracker.formattedDuration {
                    Text(duration)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            // Progress bar
            ProgressView(value: Double(tracker.completedTaskCount), total: Double(tracker.totalTaskCount))
                .tint(.green)
        }
        .padding()
    }
}

// MARK: - Task Row

struct TaskRow: View {
    let task: MissionTask
    let isCompleted: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 12) {
                // Checkbox
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isCompleted ? .green : .secondary)
                    .animation(.bouncy, value: isCompleted)

                // Task info
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(isCompleted)
                        .foregroundStyle(isCompleted ? .secondary : .primary)

                    Text(task.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding()
            .background(isCompleted ? Color.green.opacity(0.1) : Color.secondary.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    TaskChecklistView(
        mission: Mission.exampleCoffeeShopMission,
        tracker: ActiveMissionTracker(locationManager: LocationManager.shared),
        onComplete: {}
    )
}
