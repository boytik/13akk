import SwiftUI

enum AppFonts {
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .black, design: .default) }
    static func heading(_ size: CGFloat) -> Font  { .system(size: size, weight: .bold, design: .default) }
    static func body(_ size: CGFloat) -> Font     { .system(size: size, weight: .regular, design: .default) }
    static func caption(_ size: CGFloat) -> Font  { .system(size: size, weight: .semibold, design: .default) }
    static func mono(_ size: CGFloat) -> Font     { .system(size: size, weight: .semibold, design: .monospaced) }
}

enum AppSpacing {
    static let xs: CGFloat   = 4
    static let sm: CGFloat   = 8
    static let md: CGFloat   = 16
    static let lg: CGFloat   = 24
    static let xl: CGFloat   = 32
    static let xxl: CGFloat  = 48
}
