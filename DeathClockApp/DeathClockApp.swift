import SwiftUI

@main
struct DeathClockApp: App {
    @StateObject private var themeManager = ThemeManager()
    @State private var profile: UserProfile
    @State private var hasCompletedOnboarding: Bool

    init() {
        if let savedProfile = LifeCalculator.shared.loadProfile() {
            _profile = State(initialValue: savedProfile)
            _hasCompletedOnboarding = State(initialValue: true)
        } else {
            _profile = State(initialValue: UserProfile())
            _hasCompletedOnboarding = State(initialValue: false)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                profile: $profile,
                hasCompletedOnboarding: $hasCompletedOnboarding
            )
            .environmentObject(themeManager)
            .environment(\.theme, themeManager.theme)
            .onChange(of: profile.theme) { _, newTheme in
                themeManager.currentTheme = newTheme
            }
            #if os(macOS)
            .frame(minWidth: 400, minHeight: 500)
            #endif
        }
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 450, height: 600)
        #endif
    }
}

struct ContentView: View {
    @Binding var profile: UserProfile
    @Binding var hasCompletedOnboarding: Bool
    @Environment(\.theme) var theme

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainView(profile: $profile)
            } else {
                OnboardingView(profile: $profile) {
                    withAnimation {
                        hasCompletedOnboarding = true
                    }
                }
            }
        }
        .environment(\.theme, Theme.from(profile.theme))
    }
}

#Preview("Onboarding") {
    ContentView(
        profile: .constant(UserProfile()),
        hasCompletedOnboarding: .constant(false)
    )
    .environment(\.theme, .dark)
}

#Preview("Main") {
    ContentView(
        profile: .constant(UserProfile()),
        hasCompletedOnboarding: .constant(true)
    )
    .environment(\.theme, .dark)
}
