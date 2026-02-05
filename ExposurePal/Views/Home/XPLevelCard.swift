// XPLevelCard.swift
// ExposurePal

import SwiftUI
import SwiftData

struct XPLevelCard: View {
    @Environment(GamificationManager.self) private var gamificationManager

    var body: some View {
        let progress = gamificationManager.getUserProgress()
        let currentXP = progress?.totalXP ?? 0
        let currentLevel = progress?.currentLevel ?? 1
        let levelProgress = LevelService.progressToNextLevel(currentXP: currentXP, currentLevel: currentLevel)
        let xpToNext = LevelService.xpForNextLevel(currentLevel: currentLevel) - currentXP

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "star.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.yellow)

                Spacer()

                Text("Level \(currentLevel)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.blue)
            }

            Text("\(currentXP) XP")
                .font(.system(size: 36, weight: .bold, design: .rounded))

            Text(LevelService.levelName(for: currentLevel))
                .font(.caption)
                .foregroundStyle(.secondary)

            // Progress bar to next level
            ProgressView(value: levelProgress)
                .tint(.blue)

            if xpToNext > 0 {
                Text("\(xpToNext) XP to next level")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

// MARK: - Progress Ring (Alternative Display)

struct ProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.5), value: progress)
        }
    }
}

#Preview {
    XPLevelCard()
        .environment(GamificationManager())
        .padding()
}
