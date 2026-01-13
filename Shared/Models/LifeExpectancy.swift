import Foundation

struct LifeExpectancyData: Codable {
    let metadata: Metadata
    let countries: [String: GenderExpectancy]

    struct Metadata: Codable {
        let sources: [String: String]
        let note: String
    }

    struct GenderExpectancy: Codable {
        let male: Double
        let female: Double

        func expectancy(for gender: Gender) -> Double {
            switch gender {
            case .male: return male
            case .female: return female
            }
        }
    }
}

struct LifeStats {
    let birthDate: Date
    let expectedDeathDate: Date
    let lifeExpectancy: Double

    var totalExpectedDays: Double {
        expectedDeathDate.timeIntervalSince(birthDate) / 86400
    }

    var daysLived: Double {
        Date().timeIntervalSince(birthDate) / 86400
    }

    var daysRemaining: Double {
        max(0, expectedDeathDate.timeIntervalSince(Date()) / 86400)
    }

    var weeksLived: Int {
        Int(daysLived / 7)
    }

    var weeksRemaining: Int {
        Int(daysRemaining / 7)
    }

    var totalExpectedWeeks: Int {
        Int(totalExpectedDays / 7)
    }

    var percentageLived: Double {
        min(100, (daysLived / totalExpectedDays) * 100)
    }

    var secondsRemaining: TimeInterval {
        max(0, expectedDeathDate.timeIntervalSince(Date()))
    }

    func remaining(in unit: TimeUnit) -> Double {
        let seconds = secondsRemaining
        switch unit {
        case .seconds: return seconds
        case .minutes: return seconds / 60
        case .hours: return seconds / 3600
        case .days: return seconds / 86400
        case .weeks: return seconds / 604800
        case .months: return seconds / 2629746
        case .years: return seconds / 31556952
        }
    }

    func remainingComponents() -> (years: Int, months: Int, days: Int, hours: Int, minutes: Int, seconds: Int) {
        let totalSeconds = Int(secondsRemaining)
        let years = totalSeconds / 31556952
        let months = (totalSeconds % 31556952) / 2629746
        let days = (totalSeconds % 2629746) / 86400
        let hours = (totalSeconds % 86400) / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return (years, months, days, hours, minutes, seconds)
    }
}
