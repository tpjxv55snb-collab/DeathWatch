import SwiftUI

struct SimpleNumberView: View {
    let stats: LifeStats
    let unit: TimeUnit
    @Environment(\.theme) var theme

    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 20) {
            Text(formattedValue)
                .font(.system(size: 80, weight: .ultraLight, design: .rounded))
                .monospacedDigit()
                .foregroundColor(theme.primaryTextColor)
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.3), value: formattedValue)

            Text(unit.displayName.lowercased() + " remaining")
                .font(.title3)
                .fontWeight(.light)
                .foregroundColor(theme.secondaryTextColor)

            Spacer().frame(height: 20)

            percentageBar
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }

    private var formattedValue: String {
        let value = stats.remaining(in: unit)
        switch unit {
        case .years:
            return String(format: "%.2f", value)
        case .months:
            return String(format: "%.1f", value)
        case .weeks, .days:
            return String(format: "%.0f", value)
        case .hours:
            return formatLargeNumber(value)
        case .minutes:
            return formatLargeNumber(value)
        case .seconds:
            return formatLargeNumber(value)
        }
    }

    private func formatLargeNumber(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "%.2fM", value / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "%.1fK", value / 1_000)
        }
        return String(format: "%.0f", value)
    }

    private var percentageBar: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(theme.progressBackgroundColor)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(theme.progressColor)
                        .frame(width: geo.size.width * (stats.percentageLived / 100))
                }
            }
            .frame(height: 8)

            HStack {
                Text("Birth")
                    .font(.caption2)
                    .foregroundColor(theme.secondaryTextColor)
                Spacer()
                Text(String(format: "%.1f%% lived", stats.percentageLived))
                    .font(.caption2)
                    .foregroundColor(theme.accentColor)
                Spacer()
                Text("Death")
                    .font(.caption2)
                    .foregroundColor(theme.secondaryTextColor)
            }
        }
        .padding(.horizontal, 40)
    }
}

#Preview {
    let stats = LifeStats(
        birthDate: Calendar.current.date(from: DateComponents(year: 1990, month: 7, day: 1))!,
        expectedDeathDate: Calendar.current.date(from: DateComponents(year: 2070, month: 7, day: 1))!,
        lifeExpectancy: 80
    )
    return SimpleNumberView(stats: stats, unit: .days)
        .environment(\.theme, .dark)
        .background(Color.black)
}
