// Effects.swift
// ExposurePal

import SwiftUI

// MARK: - Card Modifier

struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(colorScheme == .dark ? AnyShapeStyle(.thinMaterial) : AnyShapeStyle(.white))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.08), radius: 4, y: 2)
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.12 : 0.08), radius: 32, y: 12)
    }
}

// MARK: - Difficulty Badge Modifier

struct DifficultyBadgeModifier: ViewModifier {
    let difficulty: MissionDifficulty

    func body(content: Content) -> some View {
        content
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(difficulty.color, in: Capsule())
    }
}

// MARK: - Category Badge Modifier

struct CategoryBadgeModifier: ViewModifier {
    let category: MissionCategory

    func body(content: Content) -> some View {
        content
            .font(.caption.weight(.medium))
            .foregroundStyle(category.color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(category.color.opacity(0.15), in: Capsule())
    }
}

// MARK: - Celebration Confetti

struct ConfettiModifier: ViewModifier {
    @State private var animate = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if animate {
                    ConfettiView()
                        .allowsHitTesting(false)
                }
            }
            .onAppear {
                withAnimation {
                    animate = true
                }
            }
    }
}

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var screenSize: CGSize = .zero

    var body: some View {
        GeometryReader { geometry in
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
            }
            .onAppear {
                screenSize = geometry.size
                createParticles(in: geometry.size)
                animateParticles(in: geometry.size)
            }
        }
    }

    private func createParticles(in size: CGSize) {
        let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]

        particles = (0..<50).map { _ in
            ConfettiParticle(
                color: colors.randomElement() ?? .blue,
                size: CGFloat.random(in: 4...10),
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: -20
                ),
                velocity: CGPoint(
                    x: CGFloat.random(in: -100...100),
                    y: CGFloat.random(in: 200...400)
                ),
                opacity: 1.0
            )
        }
    }

    private func animateParticles(in size: CGSize) {
        withAnimation(.linear(duration: 2)) {
            for i in particles.indices {
                particles[i].position.y = size.height + 50
                particles[i].position.x += particles[i].velocity.x
                particles[i].opacity = 0
            }
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGFloat
    var position: CGPoint
    let velocity: CGPoint
    var opacity: Double
}

// MARK: - Pulsing Animation

struct PulsingModifier: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear {
                isPulsing = true
            }
    }
}

// MARK: - Shimmer Loading Effect

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                LinearGradient(
                    colors: [
                        .clear,
                        .white.opacity(0.3),
                        .clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
            }
            .mask(content)
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 200
                }
            }
    }
}

// MARK: - XP Animation

struct XPGainModifier: ViewModifier {
    let xp: Int
    @State private var showXP = false
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if showXP {
                    Text("+\(xp) XP")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.yellow)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                        .offset(y: offset)
                        .opacity(offset < -30 ? 0 : 1)
                }
            }
            .onAppear {
                showXP = true
                withAnimation(.easeOut(duration: 1.5)) {
                    offset = -60
                }
            }
    }
}

// MARK: - View Extensions

extension View {
    func card() -> some View {
        modifier(CardModifier())
    }

    func difficultyBadge(_ difficulty: MissionDifficulty) -> some View {
        modifier(DifficultyBadgeModifier(difficulty: difficulty))
    }

    func categoryBadge(_ category: MissionCategory) -> some View {
        modifier(CategoryBadgeModifier(category: category))
    }

    func withConfetti() -> some View {
        modifier(ConfettiModifier())
    }

    func pulsing() -> some View {
        modifier(PulsingModifier())
    }

    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }

    func xpGain(_ xp: Int) -> some View {
        modifier(XPGainModifier(xp: xp))
    }
}
