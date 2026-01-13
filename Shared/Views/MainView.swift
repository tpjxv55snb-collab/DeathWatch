import SwiftUI

struct MainView: View {
    @Binding var profile: UserProfile
    @State private var stats: LifeStats
    @State private var showSettings = false
    @Environment(\.theme) var theme

    init(profile: Binding<UserProfile>) {
        self._profile = profile
        self._stats = State(initialValue: LifeCalculator.shared.calculateStats(for: profile.wrappedValue))
    }

    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()

            // Advanced background effect
            AdvancedBackgroundView(
                effect: profile.backgroundEffect,
                lifePercentage: stats.percentageLived
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                Spacer()

                visualizationView
                    .padding()

                Spacer()

                controlsBar
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(profile: $profile) {
                stats = LifeCalculator.shared.calculateStats(for: profile)
            }
        }
        .onChange(of: profile) { _, newProfile in
            stats = LifeCalculator.shared.calculateStats(for: newProfile)
            LifeCalculator.shared.saveProfile(newProfile)
        }
    }

    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("DeathClock")
                    .font(.headline)
                    .foregroundColor(theme.primaryTextColor)
                Text(profile.country)
                    .font(.caption)
                    .foregroundColor(theme.secondaryTextColor)
            }

            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.title3)
                    .foregroundColor(theme.secondaryTextColor)
            }
        }
        .padding()
    }

    @ViewBuilder
    private var visualizationView: some View {
        switch profile.preferredVisualization {
        case .countdown:
            CountdownView(stats: stats, unit: profile.preferredUnit)
        case .weeksGrid:
            WeeksGridView(stats: stats)
        case .progressRing:
            ProgressRingView(stats: stats)
        case .simpleNumber:
            SimpleNumberView(stats: stats, unit: profile.preferredUnit)
        }
    }

    private var controlsBar: some View {
        VStack(spacing: 16) {
            // Visualization picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(VisualizationType.allCases, id: \.self) { viz in
                        vizButton(viz)
                    }
                }
                .padding(.horizontal)
            }

            // Unit picker (for applicable visualizations)
            if profile.preferredVisualization == .countdown ||
               profile.preferredVisualization == .simpleNumber {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(TimeUnit.allCases, id: \.self) { unit in
                            unitButton(unit)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.bottom)
    }

    private func vizButton(_ viz: VisualizationType) -> some View {
        Button {
            withAnimation {
                profile.preferredVisualization = viz
            }
        } label: {
            Text(viz.displayName)
                .font(.caption)
                .fontWeight(profile.preferredVisualization == viz ? .semibold : .regular)
                .foregroundColor(profile.preferredVisualization == viz ? theme.accentColor : theme.secondaryTextColor)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(profile.preferredVisualization == viz ? theme.cardBackground : Color.clear)
                )
        }
    }

    private func unitButton(_ unit: TimeUnit) -> some View {
        Button {
            withAnimation {
                profile.preferredUnit = unit
            }
        } label: {
            Text(unit.displayName)
                .font(.caption2)
                .foregroundColor(profile.preferredUnit == unit ? theme.accentColor : theme.secondaryTextColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .stroke(profile.preferredUnit == unit ? theme.accentColor : theme.secondaryTextColor.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

#Preview {
    MainView(profile: .constant(UserProfile()))
        .environment(\.theme, .dark)
}
