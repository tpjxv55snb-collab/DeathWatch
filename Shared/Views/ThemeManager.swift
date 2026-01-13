import SwiftUI

struct Theme {
    let backgroundColor: Color
    let primaryTextColor: Color
    let secondaryTextColor: Color
    let accentColor: Color
    let progressColor: Color
    let progressBackgroundColor: Color
    let cardBackground: Color

    static let dark = Theme(
        backgroundColor: Color(red: 0.05, green: 0.05, blue: 0.08),
        primaryTextColor: .white,
        secondaryTextColor: Color(white: 0.6),
        accentColor: Color(red: 0.4, green: 0.6, blue: 1.0),
        progressColor: Color(red: 0.3, green: 0.5, blue: 0.9),
        progressBackgroundColor: Color(white: 0.15),
        cardBackground: Color(white: 0.1)
    )

    static let light = Theme(
        backgroundColor: Color(white: 0.96),
        primaryTextColor: Color(white: 0.1),
        secondaryTextColor: Color(white: 0.4),
        accentColor: Color(red: 0.2, green: 0.4, blue: 0.8),
        progressColor: Color(red: 0.2, green: 0.5, blue: 0.8),
        progressBackgroundColor: Color(white: 0.85),
        cardBackground: .white
    )

    static let colorful = Theme(
        backgroundColor: Color(red: 0.15, green: 0.05, blue: 0.2),
        primaryTextColor: .white,
        secondaryTextColor: Color(red: 0.8, green: 0.7, blue: 0.9),
        accentColor: Color(red: 1.0, green: 0.4, blue: 0.6),
        progressColor: LinearGradient(
            colors: [.purple, .pink, .orange],
            startPoint: .leading,
            endPoint: .trailing
        ).asColor,
        progressBackgroundColor: Color(white: 0.2),
        cardBackground: Color(red: 0.2, green: 0.1, blue: 0.25)
    )

    static let midnight = Theme(
        backgroundColor: Color(red: 0.02, green: 0.02, blue: 0.05),
        primaryTextColor: Color(red: 0.7, green: 0.8, blue: 1.0),
        secondaryTextColor: Color(red: 0.4, green: 0.5, blue: 0.7),
        accentColor: Color(red: 0.3, green: 0.4, blue: 0.8),
        progressColor: Color(red: 0.2, green: 0.3, blue: 0.7),
        progressBackgroundColor: Color(red: 0.1, green: 0.1, blue: 0.15),
        cardBackground: Color(red: 0.05, green: 0.05, blue: 0.1)
    )

    static func from(_ appTheme: AppTheme) -> Theme {
        switch appTheme {
        case .dark: return .dark
        case .light: return .light
        case .colorful: return .colorful
        case .midnight: return .midnight
        }
    }
}

extension LinearGradient {
    var asColor: Color {
        Color.purple // Fallback for gradient representation
    }
}

class ThemeManager: ObservableObject {
    @Published var currentTheme: AppTheme {
        didSet {
            theme = Theme.from(currentTheme)
        }
    }

    @Published private(set) var theme: Theme

    init(theme: AppTheme = .dark) {
        self.currentTheme = theme
        self.theme = Theme.from(theme)
    }
}

struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue = Theme.dark
}

extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}
