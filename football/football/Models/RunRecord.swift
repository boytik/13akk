import Foundation

struct RunRecord: Codable, Identifiable {
    let id: UUID
    let date: Date
    let finalScore: Int
    let finalStage: CareerStage
    let cardsPlayed: Int
    let finalResources: Resources
    let endReason: String

    static func from(state: GameState) -> RunRecord {
        RunRecord(
            id: UUID(),
            date: Date(),
            finalScore: state.score,
            finalStage: state.currentStage,
            cardsPlayed: state.cardsPlayed,
            finalResources: state.resources,
            endReason: state.isWon ? "Reached Stardom!" : state.gameOverReason
        )
    }
}
