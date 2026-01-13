import SwiftUI

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
    var size: CGFloat
    var speed: CGFloat
}

struct ParticleView: View {
    @State private var particles: [Particle] = []
    @Environment(\.theme) var theme

    let particleCount = 50
    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(theme.progressColor.opacity(particle.opacity))
                        .frame(width: particle.size, height: particle.size)
                        .position(x: particle.x, y: particle.y)
                        .blur(radius: particle.size / 3)
                }
            }
            .onAppear {
                initializeParticles(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateParticles(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func initializeParticles(in size: CGSize) {
        particles = (0..<particleCount).map { _ in
            createParticle(in: size, randomY: true)
        }
    }

    private func createParticle(in size: CGSize, randomY: Bool) -> Particle {
        Particle(
            x: CGFloat.random(in: 0...size.width),
            y: randomY ? CGFloat.random(in: 0...size.height) : -10,
            opacity: Double.random(in: 0.1...0.4),
            size: CGFloat.random(in: 2...6),
            speed: CGFloat.random(in: 0.3...1.2)
        )
    }

    private func updateParticles(in size: CGSize) {
        for i in particles.indices {
            particles[i].y += particles[i].speed

            // Slight horizontal drift
            particles[i].x += CGFloat.random(in: -0.3...0.3)

            // Fade out as they fall
            if particles[i].y > size.height * 0.7 {
                particles[i].opacity *= 0.98
            }

            // Reset particle when it falls off screen or fades out
            if particles[i].y > size.height || particles[i].opacity < 0.05 {
                particles[i] = createParticle(in: size, randomY: false)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.black
        ParticleView()
    }
    .environment(\.theme, .dark)
}
