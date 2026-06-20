import Foundation

enum PlayerPosition: String, Codable, CaseIterable, Identifiable {
    case striker    = "striker"
    case midfielder = "midfielder"
    case defender   = "defender"
    case goalkeeper = "goalkeeper"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .striker:    return "Striker"
        case .midfielder: return "Midfielder"
        case .defender:   return "Defender"
        case .goalkeeper: return "Goalkeeper"
        }
    }

    var icon: String {
        switch self {
        case .striker:    return "bolt.fill"
        case .midfielder: return "arrow.left.arrow.right"
        case .defender:   return "shield.fill"
        case .goalkeeper: return "hands.and.sparkles.fill"
        }
    }

    var flavour: String {
        switch self {
        case .striker:    return "Goals win games. You live for the net."
        case .midfielder: return "You see the pitch like a chess board."
        case .defender:   return "No one gets past you. Ever."
        case .goalkeeper: return "The last line. The crowd's hero."
        }
    }

    var bonusSkill: Int {
        switch self {
        case .striker:    return 10
        case .midfielder: return 5
        case .defender:   return 0
        case .goalkeeper: return 0
        }
    }

    var bonusFame: Int {
        switch self {
        case .striker:    return 5
        case .midfielder: return 0
        case .defender:   return -5
        case .goalkeeper: return 0
        }
    }

    var bonusMoney: Int {
        switch self {
        case .striker:    return 5
        case .midfielder: return 5
        case .defender:   return 0
        case .goalkeeper: return 0
        }
    }

    var bonusMorale: Int {
        switch self {
        case .striker:    return -5
        case .midfielder: return 5
        case .defender:   return 10
        case .goalkeeper: return 5
        }
    }
}
