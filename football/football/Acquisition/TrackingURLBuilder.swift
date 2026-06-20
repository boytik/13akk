import Foundation
import AdSupport
import AppTrackingTransparency
#if canImport(AppsFlyerLib)
import AppsFlyerLib
#endif
#if canImport(OneSignalFramework)
import OneSignalFramework
#endif

enum TrackingURLBuilder {

    private enum Param {
        static let oneSignalID   = "external_onesignal_user_id"
        static let appsFlyerUID  = "appsflyer_id"
        static let idfa          = "advertising_id"
        static let siteID        = "site_id"
        static let trafficType   = "type"
        static let adName        = "ad"
        static let adSet         = "adset"
        static let adID          = "ad_id"
        static let appVersion    = "version"
        static let bundleID      = "pakage"
        static let clickID       = "clickid"
    }

    static func build(from template: URL) async -> URL {
        await AttributionStore.shared.awaitResolution(timeout: 8)
        let afUID = await AttributionStore.shared.appsFlyerUID(timeout: 5)
        let camp  = AttributionStore.shared.campaign

        let values: [String: String] = [
            Param.oneSignalID:  oneSignalIdentifier(fallback: afUID),
            Param.appsFlyerUID: afUID,
            Param.idfa:         currentIDFA(),
            Param.siteID:       camp.siteID ?? "",
            Param.trafficType:  camp.status ?? "",
            Param.adName:       camp.adName ?? "",
            Param.adSet:        camp.adSet  ?? "",
            Param.adID:         camp.adID   ?? "",
            Param.appVersion:   appVersion(),
            Param.bundleID:     Bundle.main.bundleIdentifier ?? "",
            Param.clickID:      ""
        ]
        return substitute(values, into: template)
    }

    private static func substitute(_ values: [String: String], into template: URL) -> URL {
        var raw = template.absoluteString
            .replacingOccurrences(of: "%7B", with: "{", options: .caseInsensitive)
            .replacingOccurrences(of: "%7D", with: "}", options: .caseInsensitive)

        for (param, value) in values {
            let encoded = value.addingPercentEncoding(withAllowedCharacters: .urlQuerySafe) ?? ""
            raw = raw.replacingOccurrences(of: "{\(param)}", with: encoded)
        }
        raw = raw.replacingOccurrences(of: "\\{[a-zA-Z0-9_]+\\}", with: "", options: .regularExpression)
        return URL(string: raw) ?? template
    }

    private static func oneSignalIdentifier(fallback: String) -> String {
        #if canImport(OneSignalFramework)
        if let id = OneSignal.User.onesignalId, !id.isEmpty { return id }
        if let sub = OneSignal.User.pushSubscription.id, !sub.isEmpty { return sub }
        #endif
        return fallback
    }

    private static func currentIDFA() -> String {
        if #available(iOS 14, *), ATTrackingManager.trackingAuthorizationStatus != .authorized {
            return ""
        }
        let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        return idfa == "00000000-0000-0000-0000-000000000000" ? "" : idfa
    }

    private static func appVersion() -> String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }
}

private extension CharacterSet {
    static let urlQuerySafe = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )
}
