import Foundation

enum Gender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"

    var displayName: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        }
    }
}

enum TimeUnit: String, Codable, CaseIterable {
    case years, months, weeks, days, hours, minutes, seconds

    var displayName: String {
        rawValue.capitalized
    }
}

enum VisualizationType: String, Codable, CaseIterable {
    case countdown
    case weeksGrid
    case progressRing
    case simpleNumber

    var displayName: String {
        switch self {
        case .countdown: return "Countdown Timer"
        case .weeksGrid: return "Weeks Grid"
        case .progressRing: return "Progress Ring"
        case .simpleNumber: return "Simple Number"
        }
    }
}

struct UserProfile: Codable, Equatable {
    var birthYear: Int
    var country: String
    var gender: Gender
    var preferredUnit: TimeUnit
    var preferredVisualization: VisualizationType
    var theme: AppTheme
    var backgroundEffect: BackgroundEffect

    init(
        birthYear: Int = 1990,
        country: String = "United Kingdom",
        gender: Gender = .male,
        preferredUnit: TimeUnit = .days,
        preferredVisualization: VisualizationType = .countdown,
        theme: AppTheme = .dark,
        backgroundEffect: BackgroundEffect = .particles
    ) {
        self.birthYear = birthYear
        self.country = country
        self.gender = gender
        self.preferredUnit = preferredUnit
        self.preferredVisualization = preferredVisualization
        self.theme = theme
        self.backgroundEffect = backgroundEffect
    }

    var birthDate: Date {
        var components = DateComponents()
        components.year = birthYear
        components.month = 7
        components.day = 1
        return Calendar.current.date(from: components) ?? Date()
    }
}

enum AppTheme: String, Codable, CaseIterable {
    case dark
    case light
    case colorful
    case midnight

    var displayName: String {
        switch self {
        case .dark: return "Dark"
        case .light: return "Light"
        case .colorful: return "Colorful"
        case .midnight: return "Midnight"
        }
    }
}
