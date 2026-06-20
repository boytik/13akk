import SwiftUI

@main
struct footballApp: App {
    @UIApplicationDelegateAdaptor(LaunchCoordinator.self) private var delegate

    private static let args = CommandLine.arguments

    private static var screenshotTab: Int? {
        if let idx = args.firstIndex(of: "--screenshot-tab"), args.indices.contains(idx + 1) {
            return Int(args[idx + 1])
        }
        return nil
    }
    private static var screenshotGame: Bool { args.contains("--screenshot-game") }
    private static var screenshotDaily: Bool { args.contains("--screenshot-daily") }

    var body: some Scene {
        WindowGroup {
            if let tab = footballApp.screenshotTab {
                MainMenuView(startTab: tab)
            } else if footballApp.screenshotGame {
                MainMenuView(startTab: 0, autoStartGame: true)
            } else if footballApp.screenshotDaily {
                NavigationStack { DailyChallengeView {} }
            } else {
                RootView()
            }
        }
    }
}
