// HistoryView.swift
// ExposurePal

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(GamificationManager.self) private var gamificationManager

    @State private var missionHistory: [CompletedMission] = []

    var body: some View {
        NavigationStack {
            Group {
                if missionHistory.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("History")
            .onAppear {
                missionHistory = gamificationManager.getMissionHistory()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("No Missions Yet")
                .font(.title2.bold())

            Text("Complete your first mission to see it here!")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var historyList: some View {
        List {
            // Stats summary
            Section {
                StatsSummaryView(missions: missionHistory)
            }

            // Mission list grouped by date
            ForEach(groupedMissions.keys.sorted().reversed(), id: \.self) { date in
                Section(header: Text(formatDate(date))) {
                    ForEach(groupedMissions[date] ?? []) { mission in
                        HistoryRowView(mission: mission)
                    }
                }
            }
        }
    }

    private var groupedMissions: [Date: [CompletedMission]] {
        Dictionary(grouping: missionHistory) { mission in
            Calendar.current.startOfDay(for: mission.completedAt)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

// MARK: - Stats Summary

struct StatsSummaryView: View {
    let missions: [CompletedMission]

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                StatBox(title: "Total", value: "\(missions.count)", icon: "checkmark.circle.fill", color: .green)
                StatBox(title: "XP Earned", value: "\(totalXP)", icon: "star.fill", color: .yellow)
                StatBox(title: "Avg SUDS Drop", value: String(format: "%.1f", avgSUDSDrop), icon: "arrow.down", color: .blue)
            }
        }
    }

    private var totalXP: Int {
        missions.reduce(0) { $0 + $1.xpEarned }
    }

    private var avgSUDSDrop: Double {
        guard !missions.isEmpty else { return 0 }
        let totalDrop = missions.reduce(0) { $0 + $1.sudsImprovement }
        return Double(totalDrop) / Double(missions.count)
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - History Row

struct HistoryRowView: View {
    let mission: CompletedMission

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: mission.categoryEnum.iconName)
                    .foregroundStyle(mission.categoryEnum.color)

                Text(mission.title)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                Text("+\(mission.xpEarned) XP")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.yellow)
            }

            HStack {
                // Difficulty
                DifficultyBadge(difficulty: mission.difficultyEnum)

                Spacer()

                // SUDS change
                HStack(spacing: 4) {
                    Text("SUDS:")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("\(mission.preSUDS)")
                        .font(.caption)

                    Image(systemName: mission.sudsImprovement > 0 ? "arrow.down" : mission.sudsImprovement < 0 ? "arrow.up" : "minus")
                        .font(.caption2)
                        .foregroundStyle(mission.sudsImprovement > 0 ? .green : mission.sudsImprovement < 0 ? .red : .secondary)

                    Text("\(mission.postSUDS)")
                        .font(.caption)
                }

                // Time
                Text(formatTime(mission.completedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    HistoryView()
        .environment(GamificationManager())
        .modelContainer(for: [CompletedMission.self], inMemory: true)
}
