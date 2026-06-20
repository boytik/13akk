import Foundation

final class CardDeckService {
    static let shared = CardDeckService()

    private(set) var allCards: [Card] = []

    private let workerURL = URL(string: "https://football-swap.rowan3-f07.workers.dev")!
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }()

    private init() {
        loadCards()
    }

    func loadCards() {
        guard let url = Bundle.main.url(forResource: "cards", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            allCards = []
            return
        }
        allCards = (try? decoder.decode([Card].self, from: data)) ?? []
    }

    func availableCards(for state: GameState) -> [Card] {
        allCards.filter { card in
            guard card.stage == state.currentStage else { return false }
            guard let cond = card.conditions else { return true }
            if let min = cond.minStage, state.currentStage < min { return false }
            if let req = cond.requiredFlag, !state.flags.contains(req) { return false }
            if let forb = cond.forbiddenFlag, state.flags.contains(forb) { return false }
            return true
        }
    }

    func nextCard(for state: GameState) -> Card? {
        availableCards(for: state).randomElement()
    }

    // Fetches `count` fresh cards from the Cloudflare Worker.
    // Returns empty array on any network/parse error — caller falls back to local deck.
    func fetchRemoteCards(stage: CareerStage, flags: [String], count: Int = 3) async -> [Card] {
        var request = URLRequest(url: workerURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 10

        let body: [String: Any] = ["stage": stage.rawValue, "flags": flags, "count": count]
        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else { return [] }
        request.httpBody = httpBody

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }

        struct WorkerResponse: Decodable { let cards: [Card] }
        return (try? decoder.decode(WorkerResponse.self, from: data))?.cards ?? []
    }
}
