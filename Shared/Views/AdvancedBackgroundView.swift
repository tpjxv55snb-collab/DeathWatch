import SwiftUI

enum BackgroundEffect: String, Codable, CaseIterable {
    case none
    case particles
    case sandFlow
    case cyberSnake
    case pulseWave

    var displayName: String {
        switch self {
        case .none: return "None"
        case .particles: return "Falling Particles"
        case .sandFlow: return "Hourglass Sand"
        case .cyberSnake: return "Cyber Flow"
        case .pulseWave: return "Life Pulse"
        }
    }

    var description: String {
        switch self {
        case .none: return "Clean, minimal background"
        case .particles: return "Gentle falling dust particles"
        case .sandFlow: return "Sand grains flowing like time"
        case .cyberSnake: return "Holographic flowing lines"
        case .pulseWave: return "Heartbeat pulse synced to seconds"
        }
    }
}

struct AdvancedBackgroundView: View {
    let effect: BackgroundEffect
    let lifePercentage: Double
    @Environment(\.theme) var theme

    var body: some View {
        switch effect {
        case .none:
            EmptyView()
        case .particles:
            ParticleView()
        case .sandFlow:
            SandFlowView(lifePercentage: lifePercentage)
        case .cyberSnake:
            CyberSnakeView(lifePercentage: lifePercentage)
        case .pulseWave:
            PulseWaveView(lifePercentage: lifePercentage)
        }
    }
}

// MARK: - Sand Flow Effect
struct SandFlowView: View {
    let lifePercentage: Double
    @State private var sandGrains: [SandGrain] = []
    @Environment(\.theme) var theme

    let timer = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    let grainCount = 100

    struct SandGrain: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var speed: CGFloat
        var wobble: CGFloat
        var phase: CGFloat
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Hourglass shape hint
                hourglassShape(in: geo.size)

                // Sand grains
                ForEach(sandGrains) { grain in
                    Circle()
                        .fill(theme.accentColor.opacity(0.6))
                        .frame(width: grain.size, height: grain.size)
                        .position(x: grain.x, y: grain.y)
                }
            }
            .onAppear {
                initializeGrains(in: geo.size)
            }
            .onReceive(timer) { _ in
                updateGrains(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func hourglassShape(in size: CGSize) -> some View {
        let centerX = size.width / 2
        let neckY = size.height / 2

        return Path { path in
            // Top triangle
            path.move(to: CGPoint(x: centerX - size.width * 0.3, y: 0))
            path.addLine(to: CGPoint(x: centerX + size.width * 0.3, y: 0))
            path.addLine(to: CGPoint(x: centerX, y: neckY))
            path.closeSubpath()

            // Bottom triangle
            path.move(to: CGPoint(x: centerX, y: neckY))
            path.addLine(to: CGPoint(x: centerX + size.width * 0.3, y: size.height))
            path.addLine(to: CGPoint(x: centerX - size.width * 0.3, y: size.height))
            path.closeSubpath()
        }
        .stroke(theme.secondaryTextColor.opacity(0.1), lineWidth: 1)
    }

    private func initializeGrains(in size: CGSize) {
        sandGrains = (0..<grainCount).map { _ in
            createGrain(in: size, startAtTop: Bool.random())
        }
    }

    private func createGrain(in size: CGSize, startAtTop: Bool) -> SandGrain {
        let centerX = size.width / 2
        let spread = size.width * 0.25

        return SandGrain(
            x: centerX + CGFloat.random(in: -spread...spread),
            y: startAtTop ? CGFloat.random(in: 0...size.height * 0.4) : size.height * 0.5,
            size: CGFloat.random(in: 1...3),
            speed: CGFloat.random(in: 1...3),
            wobble: CGFloat.random(in: 0.5...2),
            phase: CGFloat.random(in: 0...(.pi * 2))
        )
    }

    private func updateGrains(in size: CGSize) {
        let centerX = size.width / 2
        let neckY = size.height / 2

        for i in sandGrains.indices {
            // Move down
            sandGrains[i].y += sandGrains[i].speed

            // Wobble horizontally
            sandGrains[i].phase += 0.1
            let wobbleAmount = sin(sandGrains[i].phase) * sandGrains[i].wobble

            // Funnel toward center as approaching neck
            if sandGrains[i].y < neckY {
                let progress = sandGrains[i].y / neckY
                let targetX = centerX + wobbleAmount
                sandGrains[i].x += (targetX - sandGrains[i].x) * 0.05 * progress
            } else {
                // Spread out after neck
                let progress = (sandGrains[i].y - neckY) / (size.height - neckY)
                sandGrains[i].x += wobbleAmount * progress * 0.5
            }

            // Reset when off screen
            if sandGrains[i].y > size.height {
                sandGrains[i] = createGrain(in: size, startAtTop: true)
                sandGrains[i].y = 0
            }
        }
    }
}

// MARK: - Cyber Snake Effect
struct CyberSnakeView: View {
    let lifePercentage: Double
    @State private var snakes: [CyberSnake] = []
    @State private var time: CGFloat = 0
    @Environment(\.theme) var theme

    let timer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()

    struct CyberSnake: Identifiable {
        let id = UUID()
        var points: [CGPoint]
        var hue: Double
        var speed: CGFloat
        var amplitude: CGFloat
    }

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                for snake in snakes {
                    drawSnake(snake, context: context, size: size)
                }
            }
            .onAppear {
                initializeSnakes(in: geo.size)
            }
            .onReceive(timer) { _ in
                time += 0.02
                updateSnakes(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func drawSnake(_ snake: CyberSnake, context: GraphicsContext, size: CGSize) {
        guard snake.points.count > 1 else { return }

        var path = Path()
        path.move(to: snake.points[0])

        for i in 1..<snake.points.count {
            path.addLine(to: snake.points[i])
        }

        let gradient = Gradient(colors: [
            Color(hue: snake.hue, saturation: 0.8, brightness: 0.9).opacity(0),
            Color(hue: snake.hue, saturation: 0.8, brightness: 0.9).opacity(0.6),
            Color(hue: snake.hue, saturation: 0.6, brightness: 1.0).opacity(0.8)
        ])

        context.stroke(
            path,
            with: .linearGradient(gradient, startPoint: snake.points.first!, endPoint: snake.points.last!),
            style: StrokeStyle(lineWidth: 2, lineCap: .round)
        )
    }

    private func initializeSnakes(in size: CGSize) {
        snakes = (0..<5).map { i in
            CyberSnake(
                points: [],
                hue: 0.55 + Double(i) * 0.05, // Blue to cyan range
                speed: CGFloat.random(in: 2...4),
                amplitude: CGFloat.random(in: 30...80)
            )
        }
    }

    private func updateSnakes(in size: CGSize) {
        for i in snakes.indices {
            var points: [CGPoint] = []
            let baseY = size.height * (0.2 + CGFloat(i) * 0.15)

            for x in stride(from: 0, to: size.width, by: 4) {
                let phase = time * snakes[i].speed + CGFloat(x) * 0.02
                let y = baseY + sin(phase) * snakes[i].amplitude
                points.append(CGPoint(x: x, y: y))
            }

            snakes[i].points = points
            snakes[i].hue = 0.55 + sin(time * 0.5 + Double(i)) * 0.1
        }
    }
}

// MARK: - Pulse Wave Effect
struct PulseWaveView: View {
    let lifePercentage: Double
    @State private var pulsePhase: CGFloat = 0
    @State private var secondPulse: Bool = false
    @Environment(\.theme) var theme

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            rippleWaves
            heartbeatLine
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onReceive(timer) { _ in
            triggerPulse()
        }
        .allowsHitTesting(false)
    }

    private var rippleWaves: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                rippleCircle(index: i)
            }
        }
    }

    private func rippleCircle(index: Int) -> some View {
        let scale = pulsePhase + CGFloat(index) * 0.2
        let opacityValue = max(0, 1 - Double(scale) / 2)
        let strokeOpacity = max(0, 0.3 - Double(index) * 0.1)

        return Circle()
            .stroke(theme.accentColor.opacity(strokeOpacity), lineWidth: 2)
            .scaleEffect(scale)
            .opacity(opacityValue)
            .animation(.easeOut(duration: 1), value: pulsePhase)
    }

    private var heartbeatLine: some View {
        HeartbeatLine(phase: pulsePhase, trigger: secondPulse)
            .stroke(theme.accentColor.opacity(0.5), lineWidth: 1.5)
            .frame(height: 60)
    }

    private func triggerPulse() {
        withAnimation(.easeOut(duration: 0.3)) {
            pulsePhase = 0.1
            secondPulse.toggle()
        }
        withAnimation(.easeOut(duration: 0.7).delay(0.3)) {
            pulsePhase = 1.5
        }
    }
}

struct HeartbeatLine: Shape {
    var phase: CGFloat
    var trigger: Bool

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        let width = rect.width

        path.move(to: CGPoint(x: 0, y: midY))

        // Flat line
        path.addLine(to: CGPoint(x: width * 0.3, y: midY))

        // Heartbeat spike
        let spikeHeight = rect.height * 0.4 * min(phase * 3, 1)
        path.addLine(to: CGPoint(x: width * 0.35, y: midY - spikeHeight * 0.3))
        path.addLine(to: CGPoint(x: width * 0.4, y: midY + spikeHeight))
        path.addLine(to: CGPoint(x: width * 0.45, y: midY - spikeHeight * 0.8))
        path.addLine(to: CGPoint(x: width * 0.5, y: midY + spikeHeight * 0.2))
        path.addLine(to: CGPoint(x: width * 0.55, y: midY))

        // Flat line continues
        path.addLine(to: CGPoint(x: width, y: midY))

        return path
    }
}

#Preview("Sand Flow") {
    ZStack {
        Color.black
        SandFlowView(lifePercentage: 42)
    }
    .environment(\.theme, .dark)
}

#Preview("Cyber Snake") {
    ZStack {
        Color.black
        CyberSnakeView(lifePercentage: 42)
    }
    .environment(\.theme, .dark)
}

#Preview("Pulse Wave") {
    ZStack {
        Color.black
        PulseWaveView(lifePercentage: 42)
    }
    .environment(\.theme, .dark)
}
