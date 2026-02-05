// AchievementsGridView.swift
// ExposurePal

import SwiftUI

struct AchievementsGridView: View {
    @Environment(GamificationManager.self) private var gamificationManager

    var body: some View {
        let unlockedIds = gamificationManager.getUnlockedAchievements()

        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(AppData.achievements, id: \.id) { achievement in
                AchievementCard(
                    achievement: achievement,
                    isUnlocked: unlockedIds.contains(achievement.id)
                )
            }
        }
    }
}

// MARK: - Achievement Card

struct AchievementCard: View {
    let achievement: Achievement
    let isUnlocked: Bool

    @State private var showDetail = false

    var body: some View {
        Button {
            showDetail = true
        } label: {
            VStack(spacing: 8) {
                Image(systemName: achievement.iconName)
                    .font(.title)
                    .foregroundStyle(isUnlocked ? .yellow : .gray)
                    .opacity(isUnlocked ? 1.0 : 0.5)

                Text(achievement.title)
                    .font(.caption2)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(isUnlocked ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
            .background(isUnlocked ? Color.yellow.opacity(0.15) : Color.secondary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isUnlocked ? Color.yellow.opacity(0.5) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            AchievementDetailView(achievement: achievement, isUnlocked: isUnlocked)
                .presentationDetents([.medium])
        }
    }
}

// MARK: - Achievement Detail View

struct AchievementDetailView: View {
    let achievement: Achievement
    let isUnlocked: Bool

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: achievement.iconName)
                .font(.system(size: 60))
                .foregroundStyle(isUnlocked ? .yellow : .gray)
                .padding()
                .background(
                    Circle()
                        .fill(isUnlocked ? Color.yellow.opacity(0.2) : Color.secondary.opacity(0.1))
                )

            // Title
            VStack(spacing: 8) {
                Text(achievement.title)
                    .font(.title2.bold())

                if isUnlocked {
                    Label("Unlocked", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.subheadline)
                } else {
                    Label("Locked", systemImage: "lock.fill")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }
            }

            // Description
            Text(achievement.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            // Requirement
            VStack(spacing: 4) {
                Text("Requirement")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(achievement.requirement.description)
                    .font(.subheadline.weight(.medium))
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // XP Reward
            HStack {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text("+\(achievement.xpReward) XP")
                    .fontWeight(.semibold)
            }

            Spacer()

            Button("Close") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    AchievementsGridView()
        .environment(GamificationManager())
        .padding()
}
