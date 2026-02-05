// StreakCard.swift
// ExposurePal

import SwiftUI
import SwiftData

struct StreakCard: View {
    @Environment(GamificationManager.self) private var gamificationManager

    var body: some View {
        let progress = gamificationManager.getUserProgress()
        let streak = progress?.currentStreak ?? 0
        let isAtRisk = StreakService.isStreakAtRisk(lastMissionDate: progress?.lastMissionDate)

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: streak > 0 ? "flame.fill" : "flame")
                    .font(.title2)
                    .foregroundStyle(streak > 0 ? .orange : .gray)

                Spacer()

                if isAtRisk && streak > 0 {
                    Text("At Risk!")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                }
            }

            Text("\(streak)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(streak > 0 ? .primary : .secondary)

            Text("day streak")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let freezes = progress?.streakFreezes, freezes > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "snowflake")
                        .font(.caption2)
                    Text("\(freezes) freezes")
                        .font(.caption2)
                }
                .foregroundStyle(.blue)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

#Preview {
    StreakCard()
        .environment(GamificationManager())
        .padding()
}
