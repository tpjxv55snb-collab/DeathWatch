import SwiftUI

struct ProgressRingView: View {
    let stats: LifeStats
    @Environment(\.theme) var theme

    private let lineWidth: CGFloat = 20

    var body: some View {
        VStack(spacing: 30) {
            Text("LIFE PROGRESS")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(4)
                .foregroundColor(theme.secondaryTextColor)

            ZStack {
                // Background ring
                Circle()
                    .stroke(theme.progressBackgroundColor, lineWidth: lineWidth)

                // Progress ring
                Circle()
                    .trim(from: 0, to: stats.percentageLived / 100)
                    .stroke(
                        theme.progressColor,
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1), value: stats.percentageLived)

                // Center content
                VStack(spacing: 8) {
                    Text(String(format: "%.1f%%", stats.percentageLived))
                        .font(.system(size: 48, weight: .thin, design: .rounded))
                        .foregroundColor(theme.primaryTextColor)

                    Text("complete")
                        .font(.subheadline)
                        .foregroundColor(theme.secondaryTextColor)
                }
            }
            .frame(width: 250, height: 250)

            statsRow
        }
    }

    private var statsRow: some View {
        HStack(spacing: 40) {
            VStack(spacing: 4) {
                Text(String(format: "%.1f", stats.daysLived / 365.25))
                    .font(.title2)
                    .fontWeight(.light)
                    .foregroundColor(theme.primaryTextColor)
                Text("Years Lived")
                    .font(.caption)
                    .foregroundColor(theme.secondaryTextColor)
            }

            VStack(spacing: 4) {
                Text(String(format: "%.1f", stats.daysRemaining / 365.25))
                    .font(.title2)
                    .fontWeight(.light)
                    .foregroundColor(theme.primaryTextColor)
                Text("Years Left")
                    .font(.caption)
                    .foregroundColor(theme.secondaryTextColor)
            }
        }
    }
}

#Preview {
    let stats = LifeStats(
        birthDate: Calendar.current.date(from: DateComponents(year: 1990, month: 7, day: 1))!,
        expectedDeathDate: Calendar.current.date(from: DateComponents(year: 2070, month: 7, day: 1))!,
        lifeExpectancy: 80
    )
    return ProgressRingView(stats: stats)
        .environment(\.theme, .dark)
        .background(Color.black)
}
