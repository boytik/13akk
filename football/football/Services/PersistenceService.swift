import Foundation
import Combine

final class PersistenceService: ObservableObject {
    static let shared = PersistenceService()

    @Published private(set) var runHistory: [RunRecord] = []
    @Published private(set) var bestScore: Int = 0
    @Published private(set) var totalRuns: Int = 0
    @Published var achievements: [Achievement] = Achievement.all
    @Published private(set) var careerPoints: Int = 0
    @Published var unlockedPerkIds: Set<String> = []
    @Published var selectedPosition: PlayerPosition = .midfielder {
        didSet { saveSettings() }
    }
    @Published private(set) var bestDailyScore: Int = 0
    @Published private(set) var dailyChallengeRecord: DailyChallengeRecord? = nil

    private let historyURL: URL
    private let achievementsURL: URL
    private let metaURL: URL
    private let perksURL: URL
    private let dailyURL: URL
    private let settingsURL: URL

    private init() {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            fatalError("Documents directory unavailable")
        }
        historyURL      = docs.appendingPathComponent("run_history.json")
        achievementsURL = docs.appendingPathComponent("achievements.json")
        metaURL         = docs.appendingPathComponent("meta.json")
        perksURL        = docs.appendingPathComponent("perks.json")
        dailyURL        = docs.appendingPathComponent("daily.json")
        settingsURL     = docs.appendingPathComponent("settings.json")
        load()
    }

    func saveRun(_ record: RunRecord) {
        runHistory.insert(record, at: 0)
        if record.finalScore > bestScore { bestScore = record.finalScore }
        totalRuns = runHistory.count
        careerPoints = runHistory.map(\.finalScore).reduce(0, +) / 10
        persist()
        checkAchievements(for: record)
    }

    func saveDailyChallenge(score: Int, stage: CareerStage, won: Bool) {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        let record = DailyChallengeRecord(dateString: today, score: score, stage: stage, won: won)
        dailyChallengeRecord = record
        if score > bestDailyScore { bestDailyScore = score }
        if let data = try? JSONEncoder().encode(record) { try? data.write(to: dailyURL) }
    }

    func unlockPerk(id: String) {
        guard let perk = Perk.all.first(where: { $0.id == id }),
              !unlockedPerkIds.contains(id),
              careerPoints >= perk.cost else { return }
        unlockedPerkIds.insert(id)
        careerPoints -= perk.cost
        // Recompute careerPoints — offset from total
        let earned = runHistory.map(\.finalScore).reduce(0, +) / 10
        let spent = Perk.all.filter { unlockedPerkIds.contains($0.id) }.map(\.cost).reduce(0, +)
        careerPoints = max(0, earned - spent)
        savePerks()
    }

    func resetAll() {
        runHistory = []
        bestScore = 0
        totalRuns = 0
        careerPoints = 0
        bestDailyScore = 0
        dailyChallengeRecord = nil
        achievements = Achievement.all
        unlockedPerkIds = []
        try? FileManager.default.removeItem(at: historyURL)
        try? FileManager.default.removeItem(at: achievementsURL)
        try? FileManager.default.removeItem(at: metaURL)
        try? FileManager.default.removeItem(at: perksURL)
        try? FileManager.default.removeItem(at: dailyURL)
    }

    func unlockAchievement(id: String) {
        guard let idx = achievements.firstIndex(where: { $0.id == id && !$0.isUnlocked }) else { return }
        achievements[idx].isUnlocked = true
        achievements[idx].unlockedDate = Date()
        saveAchievements()
    }

    private func checkAchievements(for record: RunRecord) {
        let r = record.finalResources
        let isWin      = record.endReason.contains("Stardom")
        let isDepleted = record.endReason.contains("dropped")

        // Run milestones
        if totalRuns >= 1   { unlockAchievement(id: "first_run") }
        if totalRuns >= 5   { unlockAchievement(id: "5_runs") }
        if totalRuns >= 10  { unlockAchievement(id: "runs_10") }
        if totalRuns >= 25  { unlockAchievement(id: "runs_25") }
        if totalRuns >= 50  { unlockAchievement(id: "runs_50") }
        if totalRuns >= 100 { unlockAchievement(id: "runs_100") }

        // Career stages
        if record.finalStage >= .localClub           { unlockAchievement(id: "reach_local") }
        if record.finalStage >= .academy             { unlockAchievement(id: "reach_academy") }
        if record.finalStage >= .proClub             { unlockAchievement(id: "reach_pro") }
        if record.finalStage == .stardom || isWin    { unlockAchievement(id: "reach_stardom") }

        let winsCount = runHistory.filter { $0.endReason.contains("Stardom") }.count
        if winsCount >= 2 { unlockAchievement(id: "reach_stardom_twice") }

        // Score milestones
        if record.finalScore >= 50   { unlockAchievement(id: "score_50") }
        if record.finalScore >= 100  { unlockAchievement(id: "score_100") }
        if record.finalScore >= 250  { unlockAchievement(id: "score_250") }
        if record.finalScore >= 500  { unlockAchievement(id: "score_500") }
        if record.finalScore >= 750  { unlockAchievement(id: "score_750") }
        if record.finalScore >= 1000 { unlockAchievement(id: "score_1000") }
        if record.finalScore >= 1500 { unlockAchievement(id: "score_1500") }
        if record.finalScore >= 2000 { unlockAchievement(id: "score_2000") }

        // Cards played
        if record.cardsPlayed >= 10  { unlockAchievement(id: "cards_10") }
        if record.cardsPlayed >= 25  { unlockAchievement(id: "cards_25") }
        if record.cardsPlayed >= 50  { unlockAchievement(id: "50_cards") }
        if record.cardsPlayed >= 75  { unlockAchievement(id: "cards_75") }
        if record.cardsPlayed >= 100 { unlockAchievement(id: "cards_100") }

        // Resource peaks at end of run
        if r.skill  >= 80  { unlockAchievement(id: "end_skill_80") }
        if r.fame   >= 80  { unlockAchievement(id: "end_fame_80") }
        if r.money  >= 80  { unlockAchievement(id: "end_money_80") }
        if r.morale >= 80  { unlockAchievement(id: "end_morale_80") }
        if r.skill  == 100 { unlockAchievement(id: "end_skill_100") }
        if r.fame   == 100 { unlockAchievement(id: "end_fame_100") }
        if r.money  == 100 { unlockAchievement(id: "end_money_100") }
        if r.morale == 100 { unlockAchievement(id: "end_morale_100") }

        // Balance
        let allAbove50 = r.skill > 50 && r.fame > 50 && r.money > 50 && r.morale > 50
        let allAbove60 = r.skill > 60 && r.fame > 60 && r.money > 60 && r.morale > 60
        if allAbove50 { unlockAchievement(id: "end_all_50") }
        if allAbove60 { unlockAchievement(id: "end_all_60") }

        // Win conditions
        if isWin {
            unlockAchievement(id: "win_any")
            if allAbove50                    { unlockAchievement(id: "win_all_50") }
            if record.finalScore >= 1200     { unlockAchievement(id: "win_score_1200") }
            if record.cardsPlayed >= 50      { unlockAchievement(id: "win_cards_50") }
            let anyBelow20 = r.skill < 20 || r.fame < 20 || r.money < 20 || r.morale < 20
            if anyBelow20                    { unlockAchievement(id: "win_low_resource") }
        }

        // Loss types — only triggered when a resource depleted to zero
        if isDepleted {
            if record.endReason.contains("Skill")  { unlockAchievement(id: "lost_skill") }
            if record.endReason.contains("Fame")   { unlockAchievement(id: "lost_fame") }
            if record.endReason.contains("Money")  { unlockAchievement(id: "lost_money") }
            if record.endReason.contains("Morale") { unlockAchievement(id: "lost_morale") }

            let seenSkill  = runHistory.contains { $0.endReason.contains("Skill")  && $0.endReason.contains("dropped") }
            let seenFame   = runHistory.contains { $0.endReason.contains("Fame")   && $0.endReason.contains("dropped") }
            let seenMoney  = runHistory.contains { $0.endReason.contains("Money")  && $0.endReason.contains("dropped") }
            let seenMorale = runHistory.contains { $0.endReason.contains("Morale") && $0.endReason.contains("dropped") }
            if seenSkill && seenFame && seenMoney && seenMorale { unlockAchievement(id: "all_losses") }
        }

        // Special
        let anyAbove90 = r.skill >= 90 || r.fame >= 90 || r.money >= 90 || r.morale >= 90
        if anyAbove90                                        { unlockAchievement(id: "resource_90") }
        if record.finalScore >= 700 && !isWin               { unlockAchievement(id: "high_score_lost") }
        if record.cardsPlayed <= 5 && !isWin                { unlockAchievement(id: "early_loss") }
        if record.cardsPlayed >= 40 && record.finalScore >= 400 { unlockAchievement(id: "long_game") }

        // Meta — check last so other unlocks from this run count
        let unlockedCount = achievements.filter { $0.isUnlocked }.count
        if unlockedCount >= 5 { unlockAchievement(id: "collector_5") }
    }

    private func load() {
        if let data = try? Data(contentsOf: historyURL),
           let decoded = try? JSONDecoder().decode([RunRecord].self, from: data) {
            runHistory = decoded
        }
        if let data = try? Data(contentsOf: achievementsURL),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        }
        if let data = try? Data(contentsOf: perksURL),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            unlockedPerkIds = Set(decoded)
        }
        if let data = try? Data(contentsOf: settingsURL),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data),
           let posRaw = decoded["position"],
           let pos = PlayerPosition(rawValue: posRaw) {
            selectedPosition = pos
        }
        if let data = try? Data(contentsOf: dailyURL),
           let decoded = try? JSONDecoder().decode(DailyChallengeRecord.self, from: data) {
            dailyChallengeRecord = decoded
            bestDailyScore = decoded.score
        }
        totalRuns = runHistory.count
        bestScore = runHistory.map(\.finalScore).max() ?? 0
        let earned = runHistory.map(\.finalScore).reduce(0, +) / 10
        let spent = Perk.all.filter { unlockedPerkIds.contains($0.id) }.map(\.cost).reduce(0, +)
        careerPoints = max(0, earned - spent)
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(runHistory) {
            try? data.write(to: historyURL)
        }
    }

    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(achievements) {
            try? data.write(to: achievementsURL)
        }
    }

    private func savePerks() {
        if let data = try? JSONEncoder().encode(Array(unlockedPerkIds)) {
            try? data.write(to: perksURL)
        }
    }

    private func saveSettings() {
        let dict = ["position": selectedPosition.rawValue]
        if let data = try? JSONEncoder().encode(dict) {
            try? data.write(to: settingsURL)
        }
    }
}
