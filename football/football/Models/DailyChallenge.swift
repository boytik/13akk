import Foundation

struct DailyChallenge {
    let dateString: String
    let title: String
    let subtitle: String
    let startingResources: Resources
    let scoreMultiplier: Double
    let rulesText: String

    static func forDate(_ date: Date = Date()) -> DailyChallenge {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let dateStr = fmt.string(from: date)

        // Deterministic seed from date integer
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let seed = ((components.year ?? 2026) * 10000) + ((components.month ?? 1) * 100) + (components.day ?? 1)
        var rng = SeededRandom(seed: seed)

        let templates: [(title: String, subtitle: String, res: Resources, mult: Double, rules: String)] = [
            ("Hungry & Broke",    "Start with no money",
             Resources(skill: 50, fame: 50, money: 10, morale: 60),  1.0,
             "Money starts at 10. Make it work."),
            ("Unknown Rookie",    "Start without fame",
             Resources(skill: 60, fame: 10, money: 50, morale: 50),  1.2,
             "Fame starts at 10, but score 20% more."),
            ("Burnout Mode",      "Low morale start",
             Resources(skill: 55, fame: 55, money: 55, morale: 15),  1.3,
             "Morale starts at 15. High risk, +30% score."),
            ("Raw Talent",        "Pure skill, nothing else",
             Resources(skill: 80, fame: 20, money: 20, morale: 40),  1.0,
             "Skill is 80 but everything else is low."),
            ("Double Points Day", "Everything counts double",
             Resources(skill: 40, fame: 40, money: 40, morale: 40),  2.0,
             "Start weaker, but every card gives 2x score."),
            ("Ice Cold Start",    "All stats low",
             Resources(skill: 25, fame: 25, money: 25, morale: 25),  1.5,
             "Rock bottom start. Survive to dominate. +50% score."),
            ("Rich Kid",          "Money but no heart",
             Resources(skill: 30, fame: 60, money: 90, morale: 30),  1.1,
             "Wallet full, legs rusty. Prove it matters."),
            ("Fan Favourite",     "Start as a local celebrity",
             Resources(skill: 40, fame: 80, money: 40, morale: 60),  1.0,
             "The crowd loves you. Live up to it."),
        ]

        let idx = rng.next(upperBound: templates.count)
        let t = templates[idx]
        return DailyChallenge(
            dateString: dateStr,
            title: t.title,
            subtitle: t.subtitle,
            startingResources: t.res,
            scoreMultiplier: t.mult,
            rulesText: t.rules
        )
    }
}

struct DailyChallengeRecord: Codable {
    let dateString: String
    let score: Int
    let stage: CareerStage
    let won: Bool
}

// Simple seeded PRNG (xorshift32)
private struct SeededRandom {
    private var state: UInt32

    init(seed: Int) { state = UInt32(truncatingIfNeeded: seed) | 1 }

    mutating func next(upperBound: Int) -> Int {
        state ^= state << 13
        state ^= state >> 17
        state ^= state << 5
        return Int(state % UInt32(upperBound))
    }
}
