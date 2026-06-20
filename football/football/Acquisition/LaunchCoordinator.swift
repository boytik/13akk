import UIKit
import AppTrackingTransparency
#if canImport(AppsFlyerLib)
import AppsFlyerLib
#endif
#if canImport(OneSignalFramework)
import OneSignalFramework
#endif
#if canImport(Adapty)
import Adapty
import AdaptyUI
#endif

final class LaunchCoordinator: NSObject, UIApplicationDelegate {

    private var consentRequested = false

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        configureAppsFlyer()
        configureOneSignal(launchOptions: launchOptions)
        configureAdapty()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleForeground),
            name: UIApplication.didBecomeActiveNotification,
            object: nil)
        return true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        ScreenRotation.allowedMask
    }

    private func configureAppsFlyer() {
        #if canImport(AppsFlyerLib)
        guard SDKSettings.shared.appsFlyerConfigured else { return }
        let af = AppsFlyerLib.shared()
        af.initialize(devKey: SDKSettings.shared.appsFlyerDevKey,
                      appId: SDKSettings.shared.appsFlyerAppID)
        af.delegate = self
        af.waitForATTUserAuthorization(timeoutInterval: SDKSettings.trackingConsentTimeout)
        #if DEBUG
        af.isDebug = true
        #endif
        #endif
    }

    private func configureOneSignal(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        #if canImport(OneSignalFramework)
        guard SDKSettings.shared.oneSignalConfigured else { return }
        #if DEBUG
        OneSignal.Debug.setLogLevel(.LL_VERBOSE)
        #endif
        OneSignal.initialize(SDKSettings.shared.oneSignalAppID, withLaunchOptions: launchOptions)
        #endif
    }

    private func configureAdapty() {
        #if canImport(Adapty)
        guard SDKSettings.shared.adaptyConfigured else { return }
        Task.detached(priority: .utility) {
            do {
                let cfg = AdaptyConfiguration
                    .builder(withAPIKey: SDKSettings.shared.adaptyPublicKey)
                    .build()
                try await Adapty.activate(with: cfg)
                try await AdaptyUI.activate()
            } catch {}
        }
        #endif
    }

    @objc private func handleForeground() {
        #if canImport(AppsFlyerLib)
        if SDKSettings.shared.appsFlyerConfigured { AppsFlyerLib.shared().start() }
        #endif
        requestConsent()
    }

    private func requestConsent() {
        guard !consentRequested else { return }
        consentRequested = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            ATTrackingManager.requestTrackingAuthorization { _ in
                DispatchQueue.main.async { self?.schedulePushPrompt() }
            }
        }
    }

    private func schedulePushPrompt() {
        #if canImport(OneSignalFramework)
        guard SDKSettings.shared.oneSignalConfigured else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + SDKSettings.pushDelayAfterConsent) {
            OneSignal.Notifications.requestPermission({ _ in }, fallbackToSettings: true)
        }
        #endif
    }
}

#if canImport(AppsFlyerLib)
extension LaunchCoordinator: AppsFlyerLibDelegate {
    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {
        AttributionStore.shared.absorb(conversionInfo)
    }
    func onConversionDataFail(_ error: Error) {}
    func onAppOpenAttribution(_ attributionData: [AnyHashable: Any]) {
        AttributionStore.shared.absorb(attributionData)
    }
    func onAppOpenAttributionFailure(_ error: Error) {}
}
#endif
