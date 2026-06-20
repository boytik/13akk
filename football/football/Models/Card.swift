import Foundation

enum CareerStage: String, Codable, CaseIterable, Comparable {
    case street = "street"
    case localClub = "local_club"
    case academy = "academy"
    case proClub = "pro_club"
    case stardom = "stardom"

    var displayName: String {
        switch self {
        case .street:    return "Street"
        case .localClub: return "Local Club"
        case .academy:   return "Academy"
        case .proClub:   return "Pro Club"
        case .stardom:   return "Stardom"
        }
    }

    var scoreThreshold: Int {
        switch self {
        case .street:    return 0
        case .localClub: return 120
        case .academy:   return 300
        case .proClub:   return 550
        case .stardom:   return 900
        }
    }

    private var sortIndex: Int { CareerStage.allCases.firstIndex(of: self) ?? 0 }

    static func < (lhs: CareerStage, rhs: CareerStage) -> Bool {
        lhs.sortIndex < rhs.sortIndex
    }
}

struct ResourceEffects: Codable {
    var skill: Int?
    var fame: Int?
    var money: Int?
    var morale: Int?
}

struct CardChoice: Codable {
    let label: String
    let effects: ResourceEffects
    let flag: String?
    let nextCardId: String?
}

struct CardConditions: Codable {
    let minStage: CareerStage?
    let requiredFlag: String?
    let forbiddenFlag: String?
}

enum CardRarity: String, Codable {
    case normal = "normal"
    case golden = "golden"
}

struct Card: Codable, Identifiable {
    let id: String
    let stage: CareerStage
    var rarity: CardRarity = .normal
    let character: String
    let text: String
    let left: CardChoice
    let right: CardChoice
    let conditions: CardConditions?
}
