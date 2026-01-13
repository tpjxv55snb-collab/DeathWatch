import SwiftUI

struct SettingsView: View {
    @Binding var profile: UserProfile
    var onSave: () -> Void

    @Environment(\.dismiss) var dismiss
    @Environment(\.theme) var theme
    
    @State private var showingWallpaperStylePicker = false
    @State private var showingExportAlert = false
    @State private var exportMessage = ""

    var body: some View {
        NavigationStack {
            ZStack {
                theme.backgroundColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        profileSection
                        themeSection
                        effectsSection
                        exportSection
                        aboutSection
                    }
                    .padding()
                }
            }
            .navigationTitle("Settings")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onSave()
                        dismiss()
                    }
                    .foregroundColor(theme.accentColor)
                }
            }
            .sheet(isPresented: $showingWallpaperStylePicker) {
                wallpaperStylePicker
            }
            .alert("Export Status", isPresented: $showingExportAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(exportMessage)
            }
        }
    }
    
    private var wallpaperStylePicker: some View {
        NavigationStack {
            ZStack {
                theme.backgroundColor.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Choose a style for your wallpaper")
                            .font(.subheadline)
                            .foregroundColor(theme.secondaryTextColor)
                            .padding(.top)
                        
                        ForEach(WallpaperView.WallpaperStyle.allCases, id: \.self) { style in
                            Button {
                                exportWallpaperWithStyle(style)
                                showingWallpaperStylePicker = false
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(style.displayName)
                                            .font(.headline)
                                            .foregroundColor(theme.primaryTextColor)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(theme.secondaryTextColor)
                                }
                                .padding()
                                .background(theme.cardBackground)
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Wallpaper Style")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingWallpaperStylePicker = false
                    }
                    .foregroundColor(theme.accentColor)
                }
            }
        }
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Profile")

            VStack(spacing: 12) {
                HStack {
                    Text("Birth Year")
                        .foregroundColor(theme.primaryTextColor)
                    Spacer()
                    Picker("", selection: $profile.birthYear) {
                        ForEach((1920...2024).reversed(), id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }
                    .labelsHidden()
                }

                Divider().background(theme.secondaryTextColor.opacity(0.3))

                HStack {
                    Text("Country")
                        .foregroundColor(theme.primaryTextColor)
                    Spacer()
                    Menu {
                        ForEach(LifeCalculator.shared.availableCountries, id: \.self) { country in
                            Button(country) {
                                profile.country = country
                            }
                        }
                    } label: {
                        Text(profile.country)
                            .foregroundColor(theme.accentColor)
                    }
                }

                Divider().background(theme.secondaryTextColor.opacity(0.3))

                HStack {
                    Text("Gender")
                        .foregroundColor(theme.primaryTextColor)
                    Spacer()
                    Picker("", selection: $profile.gender) {
                        ForEach(Gender.allCases, id: \.self) { gender in
                            Text(gender.displayName).tag(gender)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 150)
                }
            }
            .padding()
            .background(theme.cardBackground)
            .cornerRadius(12)
        }
    }

    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Appearance")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(AppTheme.allCases, id: \.self) { appTheme in
                    themeCard(appTheme)
                }
            }
        }
    }

    private func themeCard(_ appTheme: AppTheme) -> some View {
        let cardTheme = Theme.from(appTheme)

        return Button {
            profile.theme = appTheme
        } label: {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(cardTheme.backgroundColor)
                    .frame(height: 60)
                    .overlay(
                        VStack(spacing: 4) {
                            Circle()
                                .fill(cardTheme.progressColor)
                                .frame(width: 20, height: 20)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(cardTheme.primaryTextColor)
                                .frame(width: 30, height: 4)
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(profile.theme == appTheme ? theme.accentColor : Color.clear, lineWidth: 2)
                    )

                Text(appTheme.displayName)
                    .font(.caption)
                    .foregroundColor(theme.primaryTextColor)
            }
        }
    }

    private var effectsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Background Effects")

            VStack(spacing: 8) {
                ForEach(BackgroundEffect.allCases, id: \.self) { effect in
                    effectRow(effect)
                }
            }
        }
    }

    private func effectRow(_ effect: BackgroundEffect) -> some View {
        Button {
            profile.backgroundEffect = effect
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(effect.displayName)
                        .font(.subheadline)
                        .fontWeight(profile.backgroundEffect == effect ? .semibold : .regular)
                        .foregroundColor(theme.primaryTextColor)

                    Text(effect.description)
                        .font(.caption2)
                        .foregroundColor(theme.secondaryTextColor)
                }

                Spacer()

                if profile.backgroundEffect == effect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(theme.accentColor)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(profile.backgroundEffect == effect ? theme.cardBackground : Color.clear)
            )
        }
    }

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Export")

            VStack(spacing: 12) {
                exportButton(icon: "photo", title: "Save as Wallpaper", action: exportWallpaper)
                #if os(macOS)
                exportButton(icon: "display", title: "Set as Screensaver", action: setScreensaver)
                #endif
            }
        }
    }

    private func exportButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 24)
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
            }
            .foregroundColor(theme.primaryTextColor)
            .padding()
            .background(theme.cardBackground)
            .cornerRadius(12)
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("About")

            VStack(spacing: 8) {
                Text("DeathClock")
                    .font(.headline)
                    .foregroundColor(theme.primaryTextColor)
                Text("Life expectancy data from ONS (UK) and WHO")
                    .font(.caption)
                    .foregroundColor(theme.secondaryTextColor)
                Text("Remember: every moment counts.")
                    .font(.caption)
                    .italic()
                    .foregroundColor(theme.secondaryTextColor)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(theme.cardBackground)
            .cornerRadius(12)
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.caption)
            .fontWeight(.semibold)
            .tracking(2)
            .foregroundColor(theme.secondaryTextColor)
    }

    private func exportWallpaper() {
        showingWallpaperStylePicker = true
    }

    private func setScreensaver() {
        #if os(macOS)
        // Create wallpaper view
        let stats = LifeCalculator.shared.calculateStats(for: profile)
        let wallpaperView = WallpaperView(stats: stats, profile: profile, style: .countdown)
        
        // Export with screen size
        let size = NSScreen.main?.frame.size ?? CGSize(width: 1920, height: 1080)
        
        WallpaperExporter.exportView(wallpaperView, size: size) { result in
            switch result {
            case .success(let url):
                do {
                    try WallpaperExporter.setAsDesktopWallpaper(url: url)
                    exportMessage = "Wallpaper set successfully!"
                    showingExportAlert = true
                } catch {
                    exportMessage = "Failed to set wallpaper: \(error.localizedDescription)"
                    showingExportAlert = true
                }
            case .failure(let error):
                exportMessage = "Failed to export: \(error.localizedDescription)"
                showingExportAlert = true
            }
        }
        #endif
    }
    
    private func exportWallpaperWithStyle(_ style: WallpaperView.WallpaperStyle) {
        let stats = LifeCalculator.shared.calculateStats(for: profile)
        let wallpaperView = WallpaperView(stats: stats, profile: profile, style: style)
        
        #if os(iOS)
        let size = UIScreen.main.bounds.size
        #elseif os(macOS)
        let size = NSScreen.main?.frame.size ?? CGSize(width: 1920, height: 1080)
        #endif
        
        WallpaperExporter.exportView(wallpaperView, size: size) { result in
            switch result {
            case .success:
                #if os(iOS)
                exportMessage = "Wallpaper saved to Photos!"
                #elseif os(macOS)
                exportMessage = "Wallpaper saved successfully!"
                #endif
                showingExportAlert = true
            case .failure(let error):
                exportMessage = "Failed to export: \(error.localizedDescription)"
                showingExportAlert = true
            }
        }
    }
}

#Preview {
    SettingsView(profile: .constant(UserProfile())) {}
        .environment(\.theme, .dark)
}
