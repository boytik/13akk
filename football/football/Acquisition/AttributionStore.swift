import Foundation
#if canImport(AppsFlyerLib)
import AppsFlyerLib
#endif
#if canImport(OneSignalFramework)
import OneSignalFramework
#endif

final class AttributionStore {

    static let shared = AttributionStore()
    private init() {}

    static let didResolve = Notification.Name("acq.attribution.resolved")

    struct Campaign {
        var siteID: String?
        var status: String?
        var adName: String?
        var adSet: String?
        var adID: String?
    }

    private(set) var campaign = Campaign()
    private(set) var resolved = false

    private let oneSignalMirrorKeys = [
        "af_status", "media_source", "campaign", "campaign_id",
        "af_channel", "af_adset", "af_ad", "is_first_launch", "af_sub1"
    ]

    func absorb(_ payload: [AnyHashable: Any]) {
        extractCampaign(from: payload)

        #if canImport(AppsFlyerLib)
        let afUID = AppsFlyerLib.shared().getAppsFlyerUID()
        #else
        let afUID = ""
        #endif

        syncWithOneSignal(afUID: afUID, payload: payload)

        let stringPayload = payload.reduce(into: [String: Any]()) { acc, kv in
            if let k = kv.key as? String { acc[k] = kv.value }
        }
        NotificationCenter.default.post(name: Self.didResolve, object: nil, userInfo: stringPayload)
    }

    private func extractCampaign(from payload: [AnyHashable: Any]) {
        func str(_ key: String) -> String? {
            guard let v = payload[key] else { return nil }
            let s = String(describing: v)
            return s.isEmpty ? nil : s
        }
        campaign.siteID = str("af_siteid") ?? campaign.siteID
        campaign.status = str("af_status") ?? campaign.status
        campaign.adName = str("af_ad")     ?? campaign.adName
        campaign.adSet  = str("af_adset")  ?? campaign.adSet
        campaign.adID   = str("af_ad_id")  ?? campaign.adID
        resolved = true
    }

    private func syncWithOneSignal(afUID: String, payload: [AnyHashable: Any]) {
        #if canImport(OneSignalFramework)
        guard SDKSettings.shared.oneSignalConfigured else { return }

        if !afUID.isEmpty { OneSignal.login(afUID) }

        var tags: [String: String] = afUID.isEmpty ? [:] : ["af_uid": afUID]
        for key in oneSignalMirrorKeys where payload[key] != nil {
            tags[key] = "\(payload[key]!)"
        }
        if !tags.isEmpty { OneSignal.User.addTags(tags) }

        #if canImport(AppsFlyerLib)
        if let subscriptionID = OneSignal.User.pushSubscription.id, !subscriptionID.isEmpty {
            AppsFlyerLib.shared().customerUserID = afUID
            AppsFlyerLib.shared().customData = ["onesignal_player_id": subscriptionID]
        }
        #endif
        #endif
    }

    func awaitResolution(timeout seconds: TimeInterval) async {
        guard !resolved else { return }
        let cutoff = Date().addingTimeInterval(seconds)
        while Date() < cutoff && !resolved {
            try? await Task.sleep(nanoseconds: 120_000_000)
        }
    }

    func appsFlyerUID(timeout seconds: TimeInterval) async -> String {
        #if canImport(AppsFlyerLib)
        let cutoff = Date().addingTimeInterval(seconds)
        repeat {
            let uid = AppsFlyerLib.shared().getAppsFlyerUID()
            if !uid.isEmpty { return uid }
            try? await Task.sleep(nanoseconds: 120_000_000)
        } while Date() < cutoff
        return AppsFlyerLib.shared().getAppsFlyerUID()
        #else
        return ""
        #endif
    }
}
