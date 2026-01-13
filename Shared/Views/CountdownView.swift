import SwiftUI

struct CountdownView: View {
    let stats: LifeStats
    let unit: TimeUnit
    @Environment(\.theme) var theme

    @State private var currentTime = Date()
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 30) {
            Text("TIME REMAINING")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(4)
                .foregroundColor(theme.secondaryTextColor)

            if unit == .seconds {
                fullCountdownDisplay
            } else {
                singleUnitDisplay
            }

            Text("until \(formattedDeathDate)")
                .font(.subheadline)
                .foregroundColor(theme.secondaryTextColor)

            // Always show ticking seconds
            if unit != .seconds {
                tickingSeconds
            }
        }
        .onReceive(timer) { _ in
            currentTime = Date()
            triggerPulse()
        }
    }

    private func triggerPulse() {
        withAnimation(.easeOut(duration: 0.3)) {
            pulseScale = 1.05
            pulseOpacity = 0.6
        }
        withAnimation(.easeIn(duration: 0.7).delay(0.3)) {
            pulseScale = 1.0
            pulseOpacity = 0.0
        }
    }

    private var singleUnitDisplay: some View {
        // Use currentTime to force SwiftUI to re-render
        let _ = currentTime
        return VStack(spacing: 8) {
            ZStack {
                // Pulsing glow behind the number
                Text(formattedRemaining)
                    .font(.system(size: 72, weight: .thin, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(theme.accentColor)
                    .blur(radius: 20)
                    .opacity(pulseOpacity)
                    .scaleEffect(pulseScale)

                // Main number
                Text(formattedRemaining)
                    .font(.system(size: 72, weight: .thin, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(theme.primaryTextColor)
            }

            Text(unit.displayName.uppercased())
                .font(.title3)
                .fontWeight(.medium)
                .tracking(2)
                .foregroundColor(theme.accentColor)
        }
    }

    private var tickingSeconds: some View {
        let components = stats.remainingComponents()
        return HStack(spacing: 4) {
            Image(systemName: "clock")
                .font(.caption2)
                .foregroundColor(theme.secondaryTextColor.opacity(0.6))

            Text("\(components.hours)h \(components.minutes)m ")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(theme.secondaryTextColor.opacity(0.6))

            Text("\(components.seconds)")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(theme.accentColor)
                .scaleEffect(pulseScale * 0.95 + 0.05)

            Text("s")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(theme.secondaryTextColor.opacity(0.6))
        }
        .padding(.top, 10)
    }

    private var fullCountdownDisplay: some View {
        // Use currentTime to force SwiftUI to re-render every second
        let _ = currentTime
        let components = stats.remainingComponents()
        return HStack(spacing: 20) {
            CountdownUnit(value: components.years, label: "YEARS", theme: theme)
            CountdownUnit(value: components.months, label: "MONTHS", theme: theme)
            CountdownUnit(value: components.days, label: "DAYS", theme: theme)
            CountdownUnit(value: components.hours, label: "HOURS", theme: theme)
            CountdownUnit(value: components.minutes, label: "MIN", theme: theme)
            CountdownUnit(value: components.seconds, label: "SEC", theme: theme)
        }
    }

    private var formattedRemaining: String {
        let value = stats.remaining(in: unit)
        if unit == .years || unit == .months {
            return String(format: "%.1f", value)
        }
        return String(format: "%.0f", value)
    }

    private var formattedDeathDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: stats.expectedDeathDate)
    }
}

struct CountdownUnit: View {
    let value: Int
    let label: String
    let theme: Theme

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 32, weight: .light, design: .rounded))
                .monospacedDigit()
                .foregroundColor(theme.primaryTextColor)

            Text(label)
                .font(.system(size: 9, weight: .medium))
                .tracking(1)
                .foregroundColor(theme.secondaryTextColor)
        }
        .frame(minWidth: 50)
    }
}

#Preview {
    let stats = LifeStats(
        birthDate: Calendar.current.date(from: DateComponents(year: 1990, month: 7, day: 1))!,
        expectedDeathDate: Calendar.current.date(from: DateComponents(year: 2070, month: 7, day: 1))!,
        lifeExpectancy: 80
    )
    return CountdownView(stats: stats, unit: .seconds)
        .environment(\.theme, .dark)
        .background(Color.black)
}
