import SwiftUI

enum AppColors {
    // Backgrounds
    static let background    = Color(hex: "#F8FAFC")
    static let surface       = Color(hex: "#FFFFFF")
    static let surfaceRaised = Color(hex: "#F1F5F9")
    static let surfaceSunken = Color(hex: "#E2E8F0")

    // Brand
    static let primary       = Color(hex: "#16A34A")
    static let primaryDim    = Color(hex: "#15803D")
    static let accent        = Color(hex: "#B45309")
    static let danger        = Color(hex: "#DC2626")

    // Text
    static let textPrimary   = Color(hex: "#0F172A")
    static let textSecondary = Color(hex: "#475569")
    static let textMuted     = Color(hex: "#94A3B8")

    // UI
    static let cardBorder    = Color(hex: "#E2E8F0")
    static let divider       = Color(hex: "#F1F5F9")

    // Resources
    static let skillColor  = Color(hex: "#1D4ED8")
    static let fameColor   = Color(hex: "#6D28D9")
    static let moneyColor  = Color(hex: "#059669")
    static let moraleColor = Color(hex: "#D97706")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}
