import SwiftUI
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

struct WallpaperExporter {
    @MainActor
    static func exportView<V: View>(_ view: V, size: CGSize, completion: @escaping (Result<URL, Error>) -> Void) {
        #if os(iOS)
        exportViewiOS(view, size: size, completion: completion)
        #elseif os(macOS)
        exportViewMacOS(view, size: size, completion: completion)
        #endif
    }

    #if os(iOS)
    @MainActor
    static func exportViewiOS<V: View>(_ view: V, size: CGSize, completion: @escaping (Result<URL, Error>) -> Void) {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = UIScreen.main.scale

        guard let uiImage = renderer.uiImage else {
            completion(.failure(ExportError.renderFailed))
            return
        }

        // Save to photo library
        UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)

        // Also save to temp file for sharing
        if let data = uiImage.pngData() {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("deathclock_wallpaper.png")
            do {
                try data.write(to: url)
                completion(.success(url))
            } catch {
                completion(.failure(error))
            }
        }
    }
    #endif

    #if os(macOS)
    @MainActor
    static func exportViewMacOS<V: View>(_ view: V, size: CGSize, completion: @escaping (Result<URL, Error>) -> Void) {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = NSScreen.main?.backingScaleFactor ?? 2.0

        guard let nsImage = renderer.nsImage else {
            completion(.failure(ExportError.renderFailed))
            return
        }

        // Show save panel
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.png]
        savePanel.nameFieldStringValue = "deathclock_wallpaper.png"

        savePanel.begin { response in
            if response == .OK, let url = savePanel.url {
                if let tiffData = nsImage.tiffRepresentation,
                   let bitmap = NSBitmapImageRep(data: tiffData),
                   let pngData = bitmap.representation(using: .png, properties: [:]) {
                    do {
                        try pngData.write(to: url)
                        completion(.success(url))
                    } catch {
                        completion(.failure(error))
                    }
                } else {
                    completion(.failure(ExportError.renderFailed))
                }
            }
        }
    }

    static func setAsDesktopWallpaper(url: URL) throws {
        guard let screen = NSScreen.main else {
            throw ExportError.noScreen
        }

        try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:])
    }
    #endif

    enum ExportError: LocalizedError {
        case renderFailed
        case noScreen

        var errorDescription: String? {
            switch self {
            case .renderFailed: return "Failed to render image"
            case .noScreen: return "No screen available"
            }
        }
    }
}

// MARK: - Wallpaper View
struct WallpaperView: View {
    let stats: LifeStats
    let profile: UserProfile
    let style: WallpaperStyle

    enum WallpaperStyle: CaseIterable {
        case countdown
        case weeksGrid
        case minimal
        case fullInfo

        var displayName: String {
            switch self {
            case .countdown: return "Countdown"
            case .weeksGrid: return "Weeks Grid"
            case .minimal: return "Minimal"
            case .fullInfo: return "Full Info"
            }
        }
    }

    var body: some View {
        let theme = Theme.from(profile.theme)

        ZStack {
            theme.backgroundColor

            switch style {
            case .countdown:
                countdownStyle(theme: theme)
            case .weeksGrid:
                weeksGridStyle(theme: theme)
            case .minimal:
                minimalStyle(theme: theme)
            case .fullInfo:
                fullInfoStyle(theme: theme)
            }
        }
    }

    private func countdownStyle(theme: Theme) -> some View {
        VStack(spacing: 20) {
            Spacer()

            Text(String(format: "%.0f", stats.daysRemaining))
                .font(.system(size: 120, weight: .ultraLight, design: .rounded))
                .foregroundColor(theme.primaryTextColor)

            Text("days remaining")
                .font(.title2)
                .foregroundColor(theme.secondaryTextColor)

            Spacer()
        }
    }

    private func weeksGridStyle(theme: Theme) -> some View {
        VStack(spacing: 20) {
            Text("\(stats.weeksRemaining) weeks left")
                .font(.title)
                .foregroundColor(theme.primaryTextColor)

            WeeksGridView(stats: stats)
                .environment(\.theme, theme)
        }
        .padding()
    }

    private func minimalStyle(theme: Theme) -> some View {
        VStack {
            Spacer()

            Text(String(format: "%.1f", stats.remaining(in: .years)))
                .font(.system(size: 200, weight: .ultraLight, design: .rounded))
                .foregroundColor(theme.primaryTextColor.opacity(0.8))

            Spacer()
        }
    }

    private func fullInfoStyle(theme: Theme) -> some View {
        let components = stats.remainingComponents()

        return VStack(spacing: 40) {
            Spacer()

            Text("TIME REMAINING")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(6)
                .foregroundColor(theme.secondaryTextColor)

            HStack(spacing: 24) {
                infoBlock(value: "\(components.years)", label: "YEARS", theme: theme)
                infoBlock(value: "\(components.months)", label: "MONTHS", theme: theme)
                infoBlock(value: "\(components.days)", label: "DAYS", theme: theme)
            }

            Spacer()

            ProgressView(value: stats.percentageLived / 100)
                .tint(theme.progressColor)
                .padding(.horizontal, 60)

            Text(String(format: "%.1f%% of life lived", stats.percentageLived))
                .font(.caption)
                .foregroundColor(theme.secondaryTextColor)

            Spacer()
        }
    }

    private func infoBlock(value: String, label: String, theme: Theme) -> some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 56, weight: .light, design: .rounded))
                .foregroundColor(theme.primaryTextColor)

            Text(label)
                .font(.caption)
                .tracking(2)
                .foregroundColor(theme.secondaryTextColor)
        }
    }
}

#Preview {
    WallpaperView(
        stats: LifeStats(
            birthDate: Calendar.current.date(from: DateComponents(year: 1990, month: 7, day: 1))!,
            expectedDeathDate: Calendar.current.date(from: DateComponents(year: 2070, month: 7, day: 1))!,
            lifeExpectancy: 80
        ),
        profile: UserProfile(),
        style: .countdown
    )
    .frame(width: 390, height: 844)
}
