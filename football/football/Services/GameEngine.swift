import Foundation
import Combine

final class GameEngine: ObservableObject {
    @Published private(set) var state: GameState = GameState()
    @Published private(set) var currentCard: Card? = nil
    @Published private(set) var justUnlockedStage: CareerStage? = nil
    private let deck = CardDeckService.shared
    let persistence = PersistenceService.shared

    private var remoteQueue: [Card] = []
    private var isFetching = false
    private var balancedCardStreak = 0
    private var cardsSinceGolden = 0

    func startNewRun() {
        var newState = GameState()
        applyStartBonuses(to: &newState)
        state = newState
        justUnlockedStage = nil
        balancedCardStreak = 0
        cardsSinceGolden = 0
        remoteQueue = []
        isFetching = false
        drawNextCard()
        prefetchIfNeeded()
    }

    func startDailyChallenge() {
        let challenge = DailyChallenge.forDate()
        var newState = GameState()
        newState.resources = challenge.startingResources
        newState.scoreMultiplier = challenge.scoreMultiplier
        newState.isDailyChallenge = true
        state = newState
        justUnlockedStage = nil
        balancedCardStreak = 0
        cardsSinceGolden = 0
        remoteQueue = []
        isFetching = false
        drawNextCard()
        prefetchIfNeeded()
    }

    private func applyStartBonuses(to state: inout GameState) {
        let pos = persistence.selectedPosition
        state.resources.skill  = (50 + pos.bonusSkill).clamped(to: 1...100)
        state.resources.fame   = (50 + pos.bonusFame).clamped(to: 1...100)
        state.resources.money  = (50 + pos.bonusMoney).clamped(to: 1...100)
        state.resources.morale = (50 + pos.bonusMorale).clamped(to: 1...100)

        for perkId in persistence.unlockedPerkIds {
            guard let perk = Perk.all.first(where: { $0.id == perkId }) else { continue }
            state.resources.skill  = (state.resources.skill  + perk.bonusSkill).clamped(to: 1...100)
            state.resources.fame   = (state.resources.fame   + perk.bonusFame).clamped(to: 1...100)
            state.resources.money  = (state.resources.money  + perk.bonusMoney).clamped(to: 1...100)
            state.resources.morale = (state.resources.morale + perk.bonusMorale).clamped(to: 1...100)
            if perk.scoreMultiplier > state.scoreMultiplier {
                state.scoreMultiplier = perk.scoreMultiplier
            }
        }
    }

    func applyChoice(_ choice: CardChoice) {
        guard !state.isGameOver else { return }

        state.resources.apply(choice.effects)
        if let flag = choice.flag { state.addFlag(flag) }

        let basePoints = 10 + scoreBonus(for: state.currentStage)
        state.score += Int((Double(basePoints) * state.scoreMultiplier).rounded())
        state.cardsPlayed += 1
        cardsSinceGolden += 1

        trackBalancedAchievement()

        let previousStage = state.currentStage
        state.updateStage()
        if state.currentStage > previousStage {
            justUnlockedStage = state.currentStage
            remoteQueue = []          // flush stale stage cards on promotion
        }

        if let reason = gameOverReason() {
            state.isGameOver = true
            state.isWon = reason.contains("Stardom")
            state.gameOverReason = reason
            let record = RunRecord.from(state: state)
            persistence.saveRun(record)
            if state.isDailyChallenge {
                persistence.saveDailyChallenge(score: state.score, stage: state.currentStage, won: state.isWon)
            }
            return
        }

        drawNextCard()
        prefetchIfNeeded()
    }

    func drawNextCard() {
        guard !state.isGameOver else { return }

        // Golden card every ~8 normal cards
        if cardsSinceGolden >= 8 {
            let goldenCards = deck.availableCards(for: state).filter { $0.rarity == .golden }
            if let golden = goldenCards.randomElement() {
                currentCard = golden
                cardsSinceGolden = 0
                return
            }
        }

        // Use remote card from queue first, fall back to local deck
        if let remote = remoteQueue.first {
            remoteQueue.removeFirst()
            currentCard = remote
            return
        }

        let available = deck.availableCards(for: state).filter { $0.rarity != .golden }
        if available.isEmpty {
            let reason = state.currentStage == .stardom
                ? "You reached Stardom! Football legend."
                : "Ran out of cards at \(state.currentStage.displayName)."
            state.isGameOver = true
            state.isWon = state.currentStage == .stardom
            state.gameOverReason = reason
            let record = RunRecord.from(state: state)
            persistence.saveRun(record)
            if state.isDailyChallenge {
                persistence.saveDailyChallenge(score: state.score, stage: state.currentStage, won: state.isWon)
            }
            return
        }
        currentCard = available.randomElement()
    }

    // Pre-fetch 3 remote cards in the background when queue has fewer than 2
    private func prefetchIfNeeded() {
        guard !isFetching, remoteQueue.count < 2 else { return }
        isFetching = true
        let stage = state.currentStage
        let flags = state.flags

        Task { [weak self] in
            guard let self else { return }
            let cards = await deck.fetchRemoteCards(stage: stage, flags: flags, count: 3)
            await MainActor.run {
                // Only add if still on the same stage
                if self.state.currentStage == stage {
                    self.remoteQueue.append(contentsOf: cards)
                }
                self.isFetching = false
            }
        }
    }

    private func trackBalancedAchievement() {
        let r = state.resources
        let allAbove30 = r.skill > 30 && r.fame > 30 && r.money > 30 && r.morale > 30
        if allAbove30 {
            balancedCardStreak += 1
            if balancedCardStreak >= 20 { persistence.unlockAchievement(id: "balanced") }
        } else {
            balancedCardStreak = 0
        }
    }

    private func gameOverReason() -> String? {
        if state.currentStage == .stardom && state.score >= 1000 {
            return "You reached Stardom! Football legend."
        }
        if let name = state.resources.depletedName() {
            return "\(name) dropped to zero."
        }
        if let name = state.resources.maxedName() {
            return "\(name) maxed out — \(maxedFlavour(name))."
        }
        return nil
    }

    private func maxedFlavour(_ name: String) -> String {
        switch name {
        case "Skill":  return "you became obsessed, lost everything else"
        case "Fame":   return "the pressure crushed you"
        case "Money":  return "you forgot why you started"
        case "Morale": return "burnout hit hard"
        default:       return "balance was lost"
        }
    }

    private func scoreBonus(for stage: CareerStage) -> Int {
        switch stage {
        case .street:    return 0
        case .localClub: return 5
        case .academy:   return 10
        case .proClub:   return 20
        case .stardom:   return 40
        }
    }
}
