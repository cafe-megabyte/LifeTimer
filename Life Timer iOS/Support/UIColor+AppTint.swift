import UIKit

// Nonisolated, because UIKit and SwiftUI may resolve dynamic colours off the main thread.
nonisolated extension UIColor {
    /// The app's tint colour, derived from the green of `AppIcon.icon`.
    ///
    /// The icon's own greens are too light for text on white, so light mode uses a darker shade
    /// of the same hue. Each appearance has a stronger variant for Increase Contrast.
    static let appTint = UIColor { traits in
        let isHighContrast = traits.accessibilityContrast == .high
        switch traits.userInterfaceStyle {
        case .dark:
            return isHighContrast ? UIColor(rgb: 0xA2FF2E) : UIColor(rgb: 0x2CF04E)
        default:
            return isHighContrast ? UIColor(rgb: 0x007D25) : UIColor(rgb: 0x00992E)
        }
    }

    /// Creates an opaque sRGB colour from a hex value such as `0x00992E`.
    private convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}
