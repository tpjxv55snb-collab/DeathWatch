import SwiftUI
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

class AppIconManager {
    static let shared = AppIconManager()

    private init() {}

    /// Updates the app icon based on life percentage
    func updateIcon(for percentage: Double) {
        #if os(iOS)
        updateiOSIcon(for: percentage)
        #elseif os(macOS)
        updateMacIcon(for: percentage)
        #endif
    }

    #if os(iOS)
    private func updateiOSIcon(for percentage: Double) {
        guard UIApplication.shared.supportsAlternateIcons else { return }

        let iconName = iconNameForPercentage(percentage)

        // Don't change if already set to this icon
        if UIApplication.shared.alternateIconName == iconName { return }

        UIApplication.shared.setAlternateIconName(iconName) { error in
            if let error = error {
                print("Error setting alternate icon: \(error)")
            }
        }
    }

    private func iconNameForPercentage(_ percentage: Double) -> String? {
        // Round to nearest 10%
        let rounded = Int((percentage / 10).rounded()) * 10
        let clamped = min(max(rounded, 10), 90)

        // nil means use primary icon (for 0% or errors)
        if clamped < 10 { return nil }

        return "AppIcon-\(clamped)"
    }
    #endif

    #if os(macOS)
    private func updateMacIcon(for percentage: Double) {
        // macOS can set dynamic dock icons
        let icon = generateIconImage(for: percentage)
        NSApp.applicationIconImage = icon
    }

    private func generateIconImage(for percentage: Double) -> NSImage {
        let size: CGFloat = 512
        let image = NSImage(size: NSSize(width: size, height: size))

        image.lockFocus()

        let rect = NSRect(x: 0, y: 0, width: size, height: size)
        let center = NSPoint(x: size / 2, y: size / 2)
        let radius = size * 0.4
        let lineWidth: CGFloat = size * 0.08

        // Background
        NSColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0).setFill()
        NSBezierPath(roundedRect: rect, xRadius: size * 0.2, yRadius: size * 0.2).fill()

        // Background ring
        let bgPath = NSBezierPath()
        bgPath.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
        bgPath.lineWidth = lineWidth
        NSColor(white: 0.2, alpha: 1.0).setStroke()
        bgPath.stroke()

        // Progress ring
        let startAngle: CGFloat = 90
        let endAngle = startAngle - (CGFloat(percentage) / 100.0 * 360.0)

        let progressPath = NSBezierPath()
        progressPath.appendArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        progressPath.lineWidth = lineWidth
        progressPath.lineCapStyle = .round
        NSColor(red: 0.3, green: 0.5, blue: 0.9, alpha: 1.0).setStroke()
        progressPath.stroke()

        // Percentage text
        let text = String(format: "%.0f%%", percentage)
        let font = NSFont.systemFont(ofSize: size * 0.18, weight: .light)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.white
        ]
        let textSize = text.size(withAttributes: attributes)
        let textRect = NSRect(
            x: center.x - textSize.width / 2,
            y: center.y - textSize.height / 2,
            width: textSize.width,
            height: textSize.height
        )
        text.draw(in: textRect, withAttributes: attributes)

        image.unlockFocus()

        return image
    }
    #endif
}

// MARK: - Generate Static Icons for iOS
#if os(macOS)
extension AppIconManager {
    /// Call this once to generate all iOS icon variants
    func generateiOSIconSet(outputPath: String) {
        let sizes: [(name: String, size: CGFloat)] = [
            ("Icon-20", 20), ("Icon-20@2x", 40), ("Icon-20@3x", 60),
            ("Icon-29", 29), ("Icon-29@2x", 58), ("Icon-29@3x", 87),
            ("Icon-40", 40), ("Icon-40@2x", 80), ("Icon-40@3x", 120),
            ("Icon-60@2x", 120), ("Icon-60@3x", 180),
            ("Icon-76", 76), ("Icon-76@2x", 152),
            ("Icon-83.5@2x", 167),
            ("Icon-1024", 1024)
        ]

        for percentage in stride(from: 10, through: 90, by: 10) {
            let folderName = "AppIcon-\(percentage).appiconset"
            let folderPath = "\(outputPath)/\(folderName)"

            // Create folder
            try? FileManager.default.createDirectory(atPath: folderPath, withIntermediateDirectories: true)

            for sizeInfo in sizes {
                let image = generateIconImage(for: Double(percentage), size: sizeInfo.size)
                let filename = "\(folderPath)/\(sizeInfo.name).png"
                saveImage(image, to: filename)
            }

            print("Generated icons for \(percentage)%")
        }
    }

    private func generateIconImage(for percentage: Double, size: CGFloat) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))

        image.lockFocus()

        let rect = NSRect(x: 0, y: 0, width: size, height: size)
        let center = NSPoint(x: size / 2, y: size / 2)
        let radius = size * 0.35
        let lineWidth: CGFloat = max(size * 0.06, 2)

        // Background
        NSColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0).setFill()
        NSBezierPath(ovalIn: rect).fill()

        // Background ring
        let bgPath = NSBezierPath()
        bgPath.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
        bgPath.lineWidth = lineWidth
        NSColor(white: 0.25, alpha: 1.0).setStroke()
        bgPath.stroke()

        // Progress ring
        let startAngle: CGFloat = 90
        let endAngle = startAngle - (CGFloat(percentage) / 100.0 * 360.0)

        let progressPath = NSBezierPath()
        progressPath.appendArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        progressPath.lineWidth = lineWidth
        progressPath.lineCapStyle = .round
        NSColor(red: 0.4, green: 0.6, blue: 1.0, alpha: 1.0).setStroke()
        progressPath.stroke()

        image.unlockFocus()

        return image
    }

    private func saveImage(_ image: NSImage, to path: String) {
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            return
        }
        try? pngData.write(to: URL(fileURLWithPath: path))
    }
}
#endif
