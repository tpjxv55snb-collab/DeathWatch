import Foundation

class LifeCalculator {
    static let shared = LifeCalculator()

    private var lifeExpectancyData: LifeExpectancyData?

    private init() {
        loadData()
    }

    private func loadData() {
        guard let url = Bundle.main.url(forResource: "life_expectancy", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            // Fallback to embedded data
            loadEmbeddedData()
            return
        }

        do {
            lifeExpectancyData = try JSONDecoder().decode(LifeExpectancyData.self, from: data)
        } catch {
            print("Error loading life expectancy data: \(error)")
            loadEmbeddedData()
        }
    }

    private func loadEmbeddedData() {
        // Embedded fallback data
        let defaultData: [String: LifeExpectancyData.GenderExpectancy] = [
            "United Kingdom": .init(male: 79.0, female: 82.9),
            "United States": .init(male: 74.8, female: 80.2),
            "Japan": .init(male: 81.5, female: 87.6),
            "Germany": .init(male: 78.6, female: 83.4),
            "France": .init(male: 79.3, female: 85.3),
            "Canada": .init(male: 80.0, female: 84.1),
            "Australia": .init(male: 81.3, female: 85.3)
        ]

        lifeExpectancyData = LifeExpectancyData(
            metadata: .init(sources: ["default": "WHO 2023"], note: "Fallback data"),
            countries: defaultData
        )
    }

    var availableCountries: [String] {
        lifeExpectancyData?.countries.keys.sorted() ?? []
    }

    func lifeExpectancy(for country: String, gender: Gender) -> Double {
        guard let data = lifeExpectancyData?.countries[country] else {
            // Default to world average
            return gender == .male ? 73.0 : 78.0
        }
        return data.expectancy(for: gender)
    }

    func calculateStats(for profile: UserProfile) -> LifeStats {
        let expectancy = lifeExpectancy(for: profile.country, gender: profile.gender)

        let birthDate = profile.birthDate
        let expectedDeathDate = Calendar.current.date(
            byAdding: .year,
            value: Int(expectancy),
            to: birthDate
        ) ?? Date()

        return LifeStats(
            birthDate: birthDate,
            expectedDeathDate: expectedDeathDate,
            lifeExpectancy: expectancy
        )
    }
}

// MARK: - Profile Storage
extension LifeCalculator {
    private static let profileKey = "userProfile"

    func saveProfile(_ profile: UserProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: Self.profileKey)
        }
    }

    func loadProfile() -> UserProfile? {
        guard let data = UserDefaults.standard.data(forKey: Self.profileKey),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            return nil
        }
        return profile
    }
}
