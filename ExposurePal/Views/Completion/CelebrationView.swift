// CelebrationView.swift
// ExposurePal

import SwiftUI

struct CelebrationView: View {
    let mission: Mission
    let result: MissionCompletionResult?
    let onDismiss: () -> Void

    @State private var showConfetti = false
    @State private var animateXP = false
    @State private var encouragementGenerator = EncouragementGenerator()

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Trophy icon
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.yellow)
                    .shadow(color: .yellow.opacity(0.5), radius: 20)
                    .symbolEffect(.bounce, value: showConfetti)

                // Title
                VStack(spacing: 8) {
                    Text("Mission Complete!")
                        .font(.largeTitle.bold())

                    Text(mission.title)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                // XP earned
                if let result = result {
                    VStack(spacing: 16) {
                        // Total XP
                        HStack(spacing: 8) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                            Text("+\(result.xpBreakdown.total) XP")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                        }
                        .scaleEffect(animateXP ? 1.1 : 1.0)
                        .animation(.spring(dampingFraction: 0.5), value: animateXP)

                        // XP breakdown
                        VStack(spacing: 8) {
                            ForEach(result.xpBreakdown.breakdownItems, id: \.label) { item in
                                HStack {
                                    Text(item.label)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Text("+\(item.xp)")
                                        .fontWeight(.medium)
                                }
                                .font(.subheadline)
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)

                        // Level up
                        if let levelUp = result.levelUp {
                            HStack {
                                Image(systemName: "arrow.up.circle.fill")
                                    .foregroundStyle(.green)
                                Text("Level Up! You're now a \(levelUp.newLevelName)")
                                    .fontWeight(.semibold)
                            }
                            .padding()
                            .background(.green.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        // New achievements
                        if !result.newAchievements.isEmpty {
                            VStack(spacing: 8) {
                                Text("Achievements Unlocked!")
                                    .font(.headline)

                                ForEach(result.newAchievements, id: \.id) { achievement in
                                    HStack {
                                        Image(systemName: achievement.iconName)
                                            .foregroundStyle(.yellow)
                                        Text(achievement.title)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(.yellow.opacity(0.2))
                                    .clipShape(Capsule())
                                }
                            }
                        }

                        // Streak
                        if result.newStreak > 0 {
                            HStack {
                                Image(systemName: "flame.fill")
                                    .foregroundStyle(.orange)
                                Text("\(result.newStreak) day streak!")
                                    .fontWeight(.medium)
                            }
                        }
                    }
                }

                // Encouragement message
                if let message = encouragementGenerator.message {
                    Text(message)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()

                // Done button
                Button(action: onDismiss) {
                    Text("Done")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal)
            }
            .padding()

            // Confetti
            if showConfetti {
                ConfettiView()
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            showConfetti = true
            animateXP = true

            Task {
                if let result = result {
                    let sudsReduction = mission.tasks.count // Placeholder
                    await encouragementGenerator.generateCompletionMessage(
                        mission: mission,
                        sudsReduction: sudsReduction
                    )
                }
            }
        }
    }
}

#Preview {
    CelebrationView(
        mission: Mission.exampleCoffeeShopMission,
        result: MissionCompletionResult(
            xpBreakdown: XPBreakdown(
                baseXP: 15,
                taskXP: 20,
                dailyChallengeXP: 25,
                streakBonusXP: 10,
                sudsImprovementXP: 10
            ),
            levelUp: LevelUpResult(oldLevel: 2, newLevel: 3, newLevelName: "Explorer"),
            newAchievements: [],
            newStreak: 5
        ),
        onDismiss: {}
    )
}
