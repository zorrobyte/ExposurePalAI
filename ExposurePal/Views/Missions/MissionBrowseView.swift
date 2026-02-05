// MissionBrowseView.swift
// ExposurePal

import SwiftUI

struct MissionBrowseSection: View {
    let onSelectMission: (Mission) -> Void
    let onGenerateMission: (MissionCategory, MissionDifficulty) -> Void

    @State private var selectedCategory: MissionCategory?
    @State private var selectedDifficulty: MissionDifficulty = .easy

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Browse Missions")
                .font(.title2.bold())
                .padding(.horizontal)

            // Category Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    CategoryFilterButton(
                        title: "All",
                        isSelected: selectedCategory == nil,
                        color: .gray
                    ) {
                        selectedCategory = nil
                    }

                    ForEach(MissionCategory.allCases, id: \.self) { category in
                        CategoryFilterButton(
                            title: category.displayName,
                            isSelected: selectedCategory == category,
                            color: category.color
                        ) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Difficulty Picker
            Picker("Difficulty", selection: $selectedDifficulty) {
                ForEach(MissionDifficulty.allCases, id: \.self) { difficulty in
                    Text(difficulty.displayName).tag(difficulty)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            // Mission Cards
            LazyVStack(spacing: 12) {
                // Generate new mission option
                GenerateMissionCard(
                    category: selectedCategory,
                    difficulty: selectedDifficulty,
                    onGenerate: {
                        onGenerateMission(selectedCategory ?? .social, selectedDifficulty)
                    }
                )

                // Default missions
                ForEach(filteredMissions) { mission in
                    MissionCard(mission: mission) {
                        onSelectMission(mission)
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var filteredMissions: [Mission] {
        var missions = AppData.defaultMissions

        if let category = selectedCategory {
            missions = missions.filter { $0.category == category }
        }

        missions = missions.filter { $0.difficulty == selectedDifficulty }

        return missions
    }
}

// MARK: - Category Filter Button

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? .white : color)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? color : color.opacity(0.1))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Generate Mission Card

struct GenerateMissionCard: View {
    let category: MissionCategory?
    let difficulty: MissionDifficulty
    let onGenerate: () -> Void

    var body: some View {
        Button(action: onGenerate) {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .frame(width: 44, height: 44)
                    .background(.blue.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text("Generate New Mission")
                        .font(.headline)

                    Text("AI-powered mission based on your location")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .card()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Mission Card

struct MissionCard: View {
    let mission: Mission
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: mission.category.iconName)
                    .font(.title2)
                    .foregroundStyle(mission.category.color)
                    .frame(width: 44, height: 44)
                    .background(mission.category.color.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(mission.title)
                        .font(.headline)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        DifficultyBadge(difficulty: mission.difficulty)
                        Text(mission.category.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .card()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Difficulty Badge

struct DifficultyBadge: View {
    let difficulty: MissionDifficulty

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: difficulty.iconName)
                .font(.caption2)

            Text(difficulty.displayName)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(difficulty.color, in: Capsule())
    }
}

#Preview {
    ScrollView {
        MissionBrowseSection(
            onSelectMission: { _ in },
            onGenerateMission: { _, _ in }
        )
    }
}
