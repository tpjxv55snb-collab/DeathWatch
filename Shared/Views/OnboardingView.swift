import SwiftUI

struct OnboardingView: View {
    @Binding var profile: UserProfile
    var onComplete: () -> Void

    @State private var step = 0
    @Environment(\.theme) var theme

    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                headerView

                switch step {
                case 0:
                    birthYearStep
                case 1:
                    countryStep
                case 2:
                    genderStep
                default:
                    EmptyView()
                }

                Spacer()

                navigationButtons
            }
            .padding()
        }
    }

    private var headerView: some View {
        VStack(spacing: 12) {
            Text("DeathClock")
                .font(.system(size: 36, weight: .thin, design: .rounded))
                .foregroundColor(theme.primaryTextColor)

            Text(stepTitle)
                .font(.headline)
                .foregroundColor(theme.secondaryTextColor)
        }
    }

    private var stepTitle: String {
        switch step {
        case 0: return "When were you born?"
        case 1: return "Where do you live?"
        case 2: return "What is your gender?"
        default: return ""
        }
    }

    private var birthYearStep: some View {
        VStack(spacing: 20) {
            Picker("Birth Year", selection: $profile.birthYear) {
                ForEach((1920...2024).reversed(), id: \.self) { year in
                    Text(String(year))
                        .tag(year)
                }
            }
            #if os(iOS)
            .pickerStyle(.wheel)
            .frame(height: 150)
            .colorScheme(theme.backgroundColor == Theme.light.backgroundColor ? .light : .dark)
            #elseif os(macOS)
            .pickerStyle(.menu)
            #endif
        }
    }

    private var countryStep: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(LifeCalculator.shared.availableCountries, id: \.self) { country in
                    countryRow(country)
                }
            }
        }
        .frame(maxHeight: 300)
    }

    private func countryRow(_ country: String) -> some View {
        Button {
            profile.country = country
        } label: {
            HStack {
                Text(country)
                    .foregroundColor(theme.primaryTextColor)
                Spacer()
                if profile.country == country {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(theme.accentColor)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(profile.country == country ? theme.cardBackground : Color.clear)
            )
        }
    }

    private var genderStep: some View {
        HStack(spacing: 20) {
            ForEach(Gender.allCases, id: \.self) { gender in
                genderButton(gender)
            }
        }
    }

    private func genderButton(_ gender: Gender) -> some View {
        Button {
            profile.gender = gender
        } label: {
            VStack(spacing: 12) {
                Image(systemName: gender == .male ? "person.fill" : "person.fill")
                    .font(.system(size: 40))
                Text(gender.displayName)
                    .font(.headline)
            }
            .foregroundColor(profile.gender == gender ? theme.accentColor : theme.secondaryTextColor)
            .frame(width: 120, height: 120)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(theme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(profile.gender == gender ? theme.accentColor : Color.clear, lineWidth: 2)
                    )
            )
        }
    }

    private var navigationButtons: some View {
        HStack(spacing: 20) {
            if step > 0 {
                Button("Back") {
                    withAnimation { step -= 1 }
                }
                .foregroundColor(theme.secondaryTextColor)
            }

            Spacer()

            Button(step == 2 ? "Start" : "Next") {
                if step == 2 {
                    LifeCalculator.shared.saveProfile(profile)
                    onComplete()
                } else {
                    withAnimation { step += 1 }
                }
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(theme.accentColor)
            .cornerRadius(25)
        }
        .padding(.horizontal)
    }
}

#Preview {
    OnboardingView(profile: .constant(UserProfile())) {}
        .environment(\.theme, .dark)
}
