import SwiftUI
#if canImport(Adapty)
import Adapty
import AdaptyUI
#endif

struct AdaptyOnboardingGate: View {

    var onComplete: () -> Void

    #if canImport(Adapty)
    private enum LoadState {
        case loading
        case ready(AdaptyUI.OnboardingConfiguration)
        case failed
    }
    @State private var loadState: LoadState = .loading
    #endif

    @State private var remoteURLs: [String: URL] = [:]
    @State private var activeBrowser: BrowserSession?
    @State private var isBusy = false
    @State private var completeOnBrowserDismiss = false
    @State private var initialLoadDone = false

    var body: some View {
        mainContent
            .overlay { if isBusy { busySpinner } }
            .task { await fetchOnboarding() }
            .fullScreenCover(item: $activeBrowser, onDismiss: {
                if completeOnBrowserDismiss {
                    completeOnBrowserDismiss = false
                    onComplete()
                }
            }) { session in
                WebPlayerView(
                    initialURL: session.url,
                    onPageLoaded: session.isOffer ? { landed in
                        print("[Acquisition] Page landed: \(landed.absoluteString)")
                        WebCache.shared.save(landed)
                    } : nil,
                    onUnreachable: session.isOffer ? {
                        WebCache.shared.clear()
                        completeOnBrowserDismiss = true
                        activeBrowser = nil
                    } : { activeBrowser = nil },
                    onDismiss: { activeBrowser = nil }
                )
            }
    }

    @ViewBuilder
    private var mainContent: some View {
        #if canImport(Adapty)
        switch loadState {
        case .loading:
            loadingView
        case .ready(let config):
            AdaptyOnboardingView(
                configuration: config,
                placeholder: { loadingView },
                onCloseAction: { _ in onComplete() },
                onCustomAction: { handleAction($0.actionId) },
                onError: { _ in loadState = .failed }
            )
            .ignoresSafeArea()
        case .failed:
            retryView
        }
        #else
        loadingView.task { onComplete() }
        #endif
    }

    private var loadingView: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ProgressView().tint(.white)
        }
    }

    private var busySpinner: some View {
        ZStack {
            Color.black.opacity(0.3).ignoresSafeArea()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.25)
                .padding(22)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private var retryView: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Something went wrong")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Button("Retry") {
                    Task { await fetchOnboarding(force: true) }
                }
                .buttonStyle(.borderedProminent)
                Button("Continue") { onComplete() }
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(28)
        }
    }

    private func handleAction(_ rawID: String) {
        let id = rawID.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch id {
        case "close", "skip", "dismiss":
            onComplete()
        case "website", "marketing", "offer":
            openOffer()
        default:
            if let url = remoteURLs[id] {
                activeBrowser = BrowserSession(url: url, isOffer: false)
            }
        }
    }

    private func openOffer() {
        guard !isBusy, activeBrowser == nil else { return }

        if let saved = WebCache.shared.savedURL {
            print("[Acquisition] Website pressed — using saved URL: \(saved.absoluteString)")
            isBusy = true
            Task { @MainActor in
                let reachable = await checkReachability(saved)
                isBusy = false
                if reachable {
                    activeBrowser = BrowserSession(url: saved, isOffer: true)
                } else {
                    WebCache.shared.clear()
                    onComplete()
                }
            }
            return
        }

        guard let template = remoteURLs["website"] ?? remoteURLs["marketing"] ?? remoteURLs["offer"] else {
            WebCache.shared.clear()
            onComplete()
            return
        }

        print("[Acquisition] Website pressed — building URL from template: \(template.absoluteString)")
        isBusy = true
        Task { @MainActor in
            let url = await TrackingURLBuilder.build(from: template)
            print("[Acquisition] Assembled URL: \(url.absoluteString)")
            let reachable = await checkReachability(url)
            isBusy = false
            if reachable {
                activeBrowser = BrowserSession(url: url, isOffer: true)
            } else {
                WebCache.shared.clear()
                onComplete()
            }
        }
    }

    private func checkReachability(_ url: URL) async -> Bool {
        var req = URLRequest(url: url, timeoutInterval: 8)
        req.httpMethod = "HEAD"
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse else { return true }
            return http.statusCode < 400
        } catch {
            return false
        }
    }

    @MainActor
    private func fetchOnboarding(force: Bool = false) async {
        if initialLoadDone && !force { return }
        initialLoadDone = true

        #if canImport(Adapty)
        guard SDKSettings.shared.adaptyConfigured else { onComplete(); return }

        isBusy = false
        loadState = .loading
        for attempt in 1...6 {
            do {
                let onboarding = try await Adapty.getOnboarding(
                    placementId: SDKSettings.shared.adaptyPlacement,
                    loadTimeout: 5
                )
                remoteURLs = Self.parseRemoteURLs(onboarding)
                loadState = .ready(try AdaptyUI.getOnboardingConfiguration(forOnboarding: onboarding))
                return
            } catch {
                try? await Task.sleep(nanoseconds: UInt64(min(300 * attempt, 1500)) * 1_000_000)
            }
        }
        loadState = .failed
        #else
        onComplete()
        #endif
    }

    #if canImport(Adapty)
    private static func parseRemoteURLs(_ onboarding: AdaptyOnboarding) -> [String: URL] {
        guard let dict = onboarding.remoteConfig?.dictionary as? [String: Any] else { return [:] }
        return dict.reduce(into: [:]) { result, entry in
            guard let raw = entry.value as? String,
                  let url = URL(string: raw),
                  let scheme = url.scheme?.lowercased(),
                  scheme == "http" || scheme == "https" else { return }
            result[entry.key.lowercased()] = url
        }
    }
    #endif
}

private struct BrowserSession: Identifiable {
    let id = UUID()
    let url: URL
    let isOffer: Bool
}
