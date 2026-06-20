import Foundation

struct Resources: Codable, Equatable {
    var skill: Int = 50
    var fame: Int = 50
    var money: Int = 50
    var morale: Int = 50

    static let min = 0
    static let max = 100

    mutating func apply(_ effects: ResourceEffects) {
        if let d = effects.skill  { skill  = (skill  + d).clamped(to: Resources.min...Resources.max) }
        if let d = effects.fame   { fame   = (fame   + d).clamped(to: Resources.min...Resources.max) }
        if let d = effects.money  { money  = (money  + d).clamped(to: Resources.min...Resources.max) }
        if let d = effects.morale { morale = (morale + d).clamped(to: Resources.min...Resources.max) }
    }

    var isDepleted: Bool {
        [skill, fame, money, morale].contains(Resources.min)
    }

    var isMaxed: Bool {
        [skill, fame, money, morale].contains(Resources.max)
    }

    func depletedName() -> String? {
        if skill  == Resources.min { return "Skill" }
        if fame   == Resources.min { return "Fame" }
        if money  == Resources.min { return "Money" }
        if morale == Resources.min { return "Morale" }
        return nil
    }

    func maxedName() -> String? {
        if skill  == Resources.max { return "Skill" }
        if fame   == Resources.max { return "Fame" }
        if money  == Resources.max { return "Money" }
        if morale == Resources.max { return "Morale" }
        return nil
    }
}

struct GameState: Codable {
    var resources: Resources = Resources()
    var currentStage: CareerStage = .street
    var score: Int = 0
    var cardsPlayed: Int = 0
    var flags: [String] = []
    var isGameOver: Bool = false
    var isWon: Bool = false
    var gameOverReason: String = ""
    var isDailyChallenge: Bool = false
    var scoreMultiplier: Double = 1.0

    mutating func addFlag(_ flag: String) {
        if !flags.contains(flag) { flags.append(flag) }
    }

    mutating func updateStage() {
        let next = CareerStage.allCases.last(where: { $0.scoreThreshold <= score }) ?? .street
        if next > currentStage { currentStage = next }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
