import Foundation
import Combine

@MainActor
final class WebCache: ObservableObject {

    static let shared = WebCache()

    private let ud = UserDefaults.standard
    private let key = "acq.web.saved_destination"

    @Published private(set) var savedURL: URL?

    private init() {
        if let raw = ud.string(forKey: key), let url = URL(string: raw) {
            savedURL = url
        }
    }

    func save(_ url: URL) {
        savedURL = url
        ud.set(url.absoluteString, forKey: key)
    }

    func clear() {
        savedURL = nil
        ud.removeObject(forKey: key)
    }
}
