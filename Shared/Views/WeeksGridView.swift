import SwiftUI

struct WeeksGridView: View {
    let stats: LifeStats
    @Environment(\.theme) var theme

    private let columns = 52 // weeks per year
    private let boxSize: CGFloat = 6
    private let spacing: CGFloat = 2

    var body: some View {
        VStack(spacing: 20) {
            headerView

            ScrollView {
                gridView
            }

            legendView
        }
    }

    private var headerView: some View {
        VStack(spacing: 8) {
            Text("YOUR LIFE IN WEEKS")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(4)
                .foregroundColor(theme.secondaryTextColor)

            HStack(spacing: 20) {
                statItem(value: stats.weeksLived, label: "Lived")
                statItem(value: stats.weeksRemaining, label: "Remaining")
            }
        }
    }

    private func statItem(value: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 28, weight: .light, design: .rounded))
                .foregroundColor(theme.primaryTextColor)
            Text(label)
                .font(.caption2)
                .foregroundColor(theme.secondaryTextColor)
        }
    }

    private var gridView: some View {
        let totalWeeks = stats.totalExpectedWeeks
        let weeksLived = stats.weeksLived
        let rows = (totalWeeks + columns - 1) / columns

        return VStack(spacing: spacing) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<columns, id: \.self) { col in
                        let weekIndex = row * columns + col
                        if weekIndex < totalWeeks {
                            weekBox(index: weekIndex, lived: weekIndex < weeksLived)
                        } else {
                            Color.clear.frame(width: boxSize, height: boxSize)
                        }
                    }
                }
            }
        }
        .padding()
    }

    private func weekBox(index: Int, lived: Bool) -> some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(lived ? theme.progressColor : theme.progressBackgroundColor)
            .frame(width: boxSize, height: boxSize)
    }

    private var legendView: some View {
        HStack(spacing: 20) {
            legendItem(color: theme.progressColor, label: "Weeks Lived")
            legendItem(color: theme.progressBackgroundColor, label: "Weeks Remaining")
        }
        .font(.caption2)
        .foregroundColor(theme.secondaryTextColor)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 12, height: 12)
            Text(label)
        }
    }
}

#Preview {
    let stats = LifeStats(
        birthDate: Calendar.current.date(from: DateComponents(year: 1990, month: 7, day: 1))!,
        expectedDeathDate: Calendar.current.date(from: DateComponents(year: 2070, month: 7, day: 1))!,
        lifeExpectancy: 80
    )
    return WeeksGridView(stats: stats)
        .environment(\.theme, .dark)
        .background(Color.black)
}
