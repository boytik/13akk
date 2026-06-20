import Foundation

struct SDKSettings {

    let appsFlyerDevKey: String
    let appsFlyerAppID: String
    let oneSignalAppID: String
    let adaptyPublicKey: String
    let adaptyPlacement: String

    static let shared = SDKSettings()

    private init() {
        appsFlyerDevKey  = Self.value("APPSFLYER_DEV_KEY",      fallback: "YgFzfcdAJcavXYmABVDnDb")
        appsFlyerAppID   = Self.value("APPSFLYER_APPLE_APP_ID", fallback: "6782353227")
        oneSignalAppID   = Self.value("ONESIGNAL_APP_ID",       fallback: "5e734648-caf4-4a1a-8744-80638c792d8c")
        adaptyPublicKey  = Self.value("ADAPTY_PUBLIC_KEY",      fallback: "public_live_Uxo7Qr0v.HqIsOS2171SdfgC24GGu")
        adaptyPlacement  = Self.value("ADAPTY_PLACEMENT",       fallback: "swipe")
    }

    var appsFlyerConfigured: Bool { !appsFlyerDevKey.isEmpty && !appsFlyerAppID.isEmpty }
    var oneSignalConfigured: Bool { !oneSignalAppID.isEmpty }
    var adaptyConfigured: Bool    { !adaptyPublicKey.isEmpty }

    static let trackingConsentTimeout: TimeInterval = 60
    static let pushDelayAfterConsent: TimeInterval  = 5

    private static func value(_ key: String, fallback: String) -> String {
        if let override = Bundle.main.object(forInfoDictionaryKey: key) as? String,
           !override.isEmpty { return override }
        return fallback
    }
}
