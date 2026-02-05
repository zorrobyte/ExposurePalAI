// SUDSRatingView.swift
// ExposurePal

import SwiftUI

/// SUDS (Subjective Units of Distress Scale) rating view
struct SUDSRatingView: View {
    @Binding var rating: Int
    let isPreMission: Bool
    let onSubmit: () -> Void

    private let emojis = ["😌", "🙂", "😐", "😕", "😟", "😰", "😨", "😱", "🤯", "😵", "💀"]

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Title
            VStack(spacing: 8) {
                Text(isPreMission ? "Before We Start..." : "How Are You Feeling Now?")
                    .font(.title.bold())

                Text(isPreMission
                    ? "Rate your current anxiety level (0-10)"
                    : "Rate your anxiety after completing the mission")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            // Emoji display
            Text(emojis[rating])
                .font(.system(size: 80))
                .animation(.bouncy, value: rating)

            // Rating number
            Text("\(rating)")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(ratingColor)

            // Description
            Text(ratingDescription)
                .font(.headline)
                .foregroundStyle(.secondary)

            // Slider
            VStack(spacing: 8) {
                SUDSSlider(value: $rating)
                    .frame(height: 44)
                    .padding(.horizontal)

                HStack {
                    Text("Calm")
                        .font(.caption)
                    Spacer()
                    Text("Extreme")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            }

            Spacer()

            // Submit button
            Button(action: onSubmit) {
                Text(isPreMission ? "Start Mission" : "Complete Mission")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal)
        }
        .padding()
    }

    private var ratingColor: Color {
        switch rating {
        case 0...2: return .green
        case 3...4: return .yellow
        case 5...6: return .orange
        case 7...8: return .red
        default: return .purple
        }
    }

    private var ratingDescription: String {
        switch rating {
        case 0: return "Completely calm"
        case 1: return "Minimal anxiety"
        case 2: return "Slight unease"
        case 3: return "Mild anxiety"
        case 4: return "Moderate discomfort"
        case 5: return "Noticeable anxiety"
        case 6: return "Strong discomfort"
        case 7: return "High anxiety"
        case 8: return "Very high anxiety"
        case 9: return "Intense distress"
        case 10: return "Maximum distress"
        default: return ""
        }
    }
}

// MARK: - Custom SUDS Slider

struct SUDSSlider: View {
    @Binding var value: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Track background
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.green, .yellow, .orange, .red, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(0.3)

                // Filled track
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.green, .yellow, .orange, .red, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: CGFloat(value) / 10.0 * geometry.size.width)

                // Thumb
                Circle()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
                    .frame(width: 32, height: 32)
                    .offset(x: thumbOffset(in: geometry))
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                let newValue = Int((gesture.location.x / geometry.size.width) * 10)
                                value = min(max(newValue, 0), 10)
                            }
                    )
            }
        }
    }

    private func thumbOffset(in geometry: GeometryProxy) -> CGFloat {
        let trackWidth = geometry.size.width - 32
        return CGFloat(value) / 10.0 * trackWidth
    }
}

#Preview {
    @Previewable @State var rating = 5

    SUDSRatingView(
        rating: $rating,
        isPreMission: true,
        onSubmit: {}
    )
}
