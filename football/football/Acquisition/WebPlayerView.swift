import SwiftUI
import Combine
import WebKit
import UIKit

struct WebPlayerView: View {

    let initialURL: URL
    var onPageLoaded: ((URL) -> Void)?
    var onUnreachable: (() -> Void)?
    var onDismiss: (() -> Void)?

    @StateObject private var webState = WebState()
    @State private var orientation: UIInterfaceOrientation = .portrait

    private let toolbarSize: CGFloat = 50

    var body: some View {
        ZStack {
            Color(.systemBackground)
            layout

            if !webState.isLoaded {
                ZStack {
                    Color(.systemBackground)
                    ProgressView().scaleEffect(1.3)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: webState.isLoaded)
        .onAppear {
            ScreenRotation.enableAll()
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
            orientation = Self.activeOrientation()
        }
        .onDisappear {
            ScreenRotation.lockToPortrait()
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
            DispatchQueue.main.async { orientation = Self.activeOrientation() }
        }
    }

    @ViewBuilder
    private var layout: some View {
        if orientation.isLandscape {
            let mirrored = orientation == .landscapeLeft
            HStack(spacing: 0) {
                webCanvas
                navBar(vertical: true)
            }
            .ignoresSafeArea(edges: [.vertical, .trailing])
            .environment(\.layoutDirection, mirrored ? .rightToLeft : .leftToRight)
        } else {
            VStack(spacing: 0) {
                webCanvas
                navBar(vertical: false)
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private var webCanvas: some View {
        WebView(
            state: webState,
            url: initialURL,
            onLoaded: { onPageLoaded?($0) },
            onUnreachable: { onUnreachable?() }
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func navBar(vertical: Bool) -> some View {
        let buttons = Group {
            navButton("chevron.left",    enabled: webState.canGoBack)    { webState.goBack() }
            navButton("chevron.right",   enabled: webState.canGoForward) { webState.goForward() }
            navButton("arrow.clockwise", enabled: true)                  { webState.reload() }
            navButton("house.fill",      enabled: true)                  { webState.goHome(initialURL) }
            navButton("xmark",           enabled: true)                  { onDismiss?() }
        }

        Group {
            if vertical {
                VStack(spacing: 0) { buttons }
                    .frame(width: toolbarSize)
                    .frame(maxHeight: .infinity)
            } else {
                HStack(spacing: 0) { buttons }
                    .frame(height: toolbarSize)
                    .frame(maxWidth: .infinity)
            }
        }
        .background(Color(.secondarySystemBackground))
        .environment(\.layoutDirection, .leftToRight)
    }

    private func navButton(_ icon: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.3)
        .buttonStyle(.plain)
    }

    private static func activeOrientation() -> UIInterfaceOrientation {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let active = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        return active?.interfaceOrientation ?? .portrait
    }
}

final class WebState: NSObject, ObservableObject {
    @Published var canGoBack    = false
    @Published var canGoForward = false
    @Published var isLoaded     = false

    let webView: WKWebView
    private var observers: [NSKeyValueObservation] = []

    override init() {
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        let cfg = WKWebViewConfiguration()
        cfg.defaultWebpagePreferences = prefs
        cfg.allowsInlineMediaPlayback = true
        webView = WKWebView(frame: .zero, configuration: cfg)
        super.init()

        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.alwaysBounceVertical = true

        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(pullRefresh), for: .valueChanged)
        webView.scrollView.refreshControl = refresh

        observers = [
            webView.observe(\.canGoBack, options: [.initial, .new]) { [weak self] v, _ in
                DispatchQueue.main.async { self?.canGoBack = v.canGoBack }
            },
            webView.observe(\.canGoForward, options: [.initial, .new]) { [weak self] v, _ in
                DispatchQueue.main.async { self?.canGoForward = v.canGoForward }
            }
        ]
    }

    deinit { observers.forEach { $0.invalidate() } }

    @objc private func pullRefresh() { webView.reload() }
    func endRefresh() { webView.scrollView.refreshControl?.endRefreshing() }

    func goBack()           { webView.goBack() }
    func goForward()        { webView.goForward() }
    func reload()           { webView.reload() }
    func goHome(_ url: URL) { webView.load(URLRequest(url: url)) }
}

private struct WebView: UIViewRepresentable {
    let state: WebState
    let url: URL
    let onLoaded: (URL) -> Void
    let onUnreachable: () -> Void

    func makeCoordinator() -> NavigationWatcher {
        NavigationWatcher(state: state, onLoaded: onLoaded, onUnreachable: onUnreachable)
    }

    func makeUIView(context: Context) -> WKWebView {
        let view = state.webView
        view.navigationDelegate = context.coordinator
        if view.url == nil { view.load(URLRequest(url: url)) }
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    static func dismantleUIView(_ uiView: WKWebView, coordinator: NavigationWatcher) {
        coordinator.cancelWatchdog()
    }

    final class NavigationWatcher: NSObject, WKNavigationDelegate {
        private let state: WebState
        private let onLoaded: (URL) -> Void
        private let onUnreachable: () -> Void

        private var everLoaded   = false
        private var failureEmitted = false
        private var watchdog: Timer?

        init(state: WebState, onLoaded: @escaping (URL) -> Void, onUnreachable: @escaping () -> Void) {
            self.state       = state
            self.onLoaded    = onLoaded
            self.onUnreachable = onUnreachable
        }

        func cancelWatchdog() { watchdog?.invalidate(); watchdog = nil }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation _: WKNavigation!) {
            DispatchQueue.main.async { self.state.isLoaded = false }
            resetWatchdog()
        }

        func webView(_ webView: WKWebView,
                     decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if response.isForMainFrame,
               let http = response.response as? HTTPURLResponse,
               http.statusCode >= 400 {
                decisionHandler(.cancel)
                markDead()
                return
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didFinish _: WKNavigation!) {
            markLoaded()
            everLoaded = true
            onLoaded(webView.url ?? fallbackURL)
        }

        func webView(_ webView: WKWebView, didFail _: WKNavigation!, withError error: Error) {
            handleError(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation _: WKNavigation!, withError error: Error) {
            handleError(error)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { markDead() }

        private func resetWatchdog() {
            watchdog?.invalidate()
            watchdog = Timer.scheduledTimer(withTimeInterval: 10, repeats: false) { [weak self] _ in
                self?.markDead()
            }
        }

        private func markLoaded() {
            watchdog?.invalidate(); watchdog = nil
            DispatchQueue.main.async {
                self.state.isLoaded = true
                self.state.endRefresh()
            }
        }

        private func handleError(_ error: Error) {
            if (error as NSError).code == NSURLErrorCancelled { return }
            markDead()
        }

        private func markDead() {
            watchdog?.invalidate(); watchdog = nil
            DispatchQueue.main.async { self.state.endRefresh() }
            guard !everLoaded, !failureEmitted else { return }
            failureEmitted = true
            onUnreachable()
        }

        private var fallbackURL: URL { state.webView.url ?? URL(string: "about:blank")! }
    }
}
