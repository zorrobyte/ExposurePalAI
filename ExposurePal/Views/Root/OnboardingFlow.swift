// OnboardingFlow.swift
// ExposurePal

import SwiftUI

struct OnboardingFlow: View {
    @Environment(AppData.self) private var appData
    @Environment(LocationManager.self) private var locationManager

    @State private var currentPage: Int = 0
    @State private var selectedCategories: Set<MissionCategory> = []
    @State private var selectedComfortLevel: UserProfile.ComfortLevel = .beginner

    private let totalPages = 8

    var body: some View {
        VStack(spacing: 0) {
            // Progress indicator
            ProgressView(value: Double(currentPage + 1), total: Double(totalPages))
                .tint(.blue)
                .padding(.horizontal)
                .padding(.top)

            // Page content
            TabView(selection: $currentPage) {
                welcomePage.tag(0)
                whatIsExposureTherapyPage.tag(1)
                howAppWorksPage.tag(2)
                selectCategoriesPage.tag(3)
                selectComfortLevelPage.tag(4)
                locationPermissionPage.tag(5)
                notificationPermissionPage.tag(6)
                readyToStartPage.tag(7)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)

            // Continue button
            Button {
                if currentPage < totalPages - 1 {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    completeOnboarding()
                }
            } label: {
                Text(currentPage < totalPages - 1 ? "Continue" : "Get Started")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!canProceed)
            .padding()
        }
    }

    private var canProceed: Bool {
        switch currentPage {
        case 3: return !selectedCategories.isEmpty
        default: return true
        }
    }

    // MARK: - Pages

    private var welcomePage: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "heart.circle.fill")
                .font(.system(size: 100))
                .foregroundStyle(.blue)
                .symbolEffect(.pulse)

            Text("Welcome to ExposurePal")
                .font(.largeTitle.bold())

            Text("Your companion for facing fears and building confidence, one step at a time.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()
        }
        .padding()
    }

    private var whatIsExposureTherapyPage: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "figure.walk.motion")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            Text("What is Exposure Therapy?")
                .font(.title.bold())

            VStack(alignment: .leading, spacing: 16) {
                InfoRow(icon: "arrow.up.right", text: "Gradually face anxiety-triggering situations")
                InfoRow(icon: "brain.head.profile", text: "Retrain your brain's fear response")
                InfoRow(icon: "chart.line.uptrend.xyaxis", text: "Build lasting confidence over time")
                InfoRow(icon: "checkmark.shield", text: "Evidence-based, therapist-recommended approach")
            }
            .padding()

            Spacer()
        }
        .padding()
    }

    private var howAppWorksPage: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "map.fill")
                .font(.system(size: 80))
                .foregroundStyle(.orange)

            Text("How ExposurePal Works")
                .font(.title.bold())

            VStack(alignment: .leading, spacing: 16) {
                StepRow(number: 1, text: "Choose a mission based on your comfort level")
                StepRow(number: 2, text: "Navigate to a nearby real-world location")
                StepRow(number: 3, text: "Complete simple, achievable tasks")
                StepRow(number: 4, text: "Track your anxiety and earn XP rewards")
            }
            .padding()

            Spacer()
        }
        .padding()
    }

    private var selectCategoriesPage: some View {
        VStack(spacing: 24) {
            Text("What makes you anxious?")
                .font(.title.bold())

            Text("Select all that apply. We'll create missions to help you gradually face these situations.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(MissionCategory.allCases, id: \.self) { category in
                    CategorySelectionButton(
                        category: category,
                        isSelected: selectedCategories.contains(category),
                        action: {
                            if selectedCategories.contains(category) {
                                selectedCategories.remove(category)
                            } else {
                                selectedCategories.insert(category)
                            }
                        }
                    )
                }
            }

            Spacer()
        }
        .padding()
    }

    private var selectComfortLevelPage: some View {
        VStack(spacing: 24) {
            Text("What's your comfort level?")
                .font(.title.bold())

            Text("Start where you're comfortable. You can always adjust this later.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 12) {
                ForEach(UserProfile.ComfortLevel.allCases, id: \.self) { level in
                    ComfortLevelButton(
                        level: level,
                        isSelected: selectedComfortLevel == level,
                        action: { selectedComfortLevel = level }
                    )
                }
            }

            Spacer()
        }
        .padding()
    }

    private var locationPermissionPage: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "location.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue)

            Text("Enable Location")
                .font(.title.bold())

            Text("ExposurePal uses your location to find nearby places for missions and track your arrival.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Allow Location Access") {
                locationManager.requestAuthorization()
            }
            .buttonStyle(.borderedProminent)

            if locationManager.isAuthorized {
                Label("Location enabled", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }

            Spacer()
        }
        .padding()
    }

    private var notificationPermissionPage: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "bell.fill")
                .font(.system(size: 80))
                .foregroundStyle(.orange)

            Text("Stay on Track")
                .font(.title.bold())

            Text("Get gentle reminders to maintain your streak and celebrate your achievements.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Enable Notifications") {
                requestNotificationPermission()
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }

    private var readyToStartPage: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "star.fill")
                .font(.system(size: 100))
                .foregroundStyle(.yellow)
                .symbolEffect(.bounce)

            Text("You're All Set!")
                .font(.largeTitle.bold())

            Text("Time to take your first step towards conquering your fears. Remember: progress, not perfection.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()
        }
        .padding()
    }

    // MARK: - Actions

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    private func completeOnboarding() {
        // Save user profile
        appData.userProfile = UserProfile(
            anxietyCategories: selectedCategories,
            comfortLevel: selectedComfortLevel,
            preferredRadius: 1000
        )

        // Mark onboarding complete
        appData.hasCompletedOnboarding = true
    }
}

// MARK: - Supporting Views

struct InfoRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 30)

            Text(text)
                .font(.body)
        }
    }
}

struct StepRow: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(.blue, in: Circle())

            Text(text)
                .font(.body)
        }
    }
}

struct CategorySelectionButton: View {
    let category: MissionCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.iconName)
                    .font(.title)

                Text(category.displayName)
                    .font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? category.color.opacity(0.2) : Color.secondary.opacity(0.1))
            .foregroundStyle(isSelected ? category.color : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? category.color : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ComfortLevelButton: View {
    let level: UserProfile.ComfortLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(level.rawValue)
                        .font(.headline)

                    Text(levelDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.blue)
                }
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color.secondary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? .blue : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    private var levelDescription: String {
        switch level {
        case .beginner: return "Observation-focused tasks with minimal interaction"
        case .intermediate: return "Brief interactions and slightly longer exposure"
        case .advanced: return "Complex interactions and extended exposure"
        }
    }
}

#Preview {
    OnboardingFlow()
        .environment(AppData.shared)
        .environment(LocationManager.shared)
}
