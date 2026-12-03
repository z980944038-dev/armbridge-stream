import Foundation

public enum StreamSubscriptionTier: String, Codable, Equatable, Sendable {
    case free
    case proMonthly
    case proAnnual
}

public enum StreamFeatureGate: String, CaseIterable, Sendable {
    case localLanStreaming
    case singleTouchPreset
    case unlimitedTouchPresets
    case highRefresh120HzHDR
    case encryptedCloudLayoutSync
    case customMacroChords
}

/// StoreKit 2 compliant feature entitlement evaluator (App Store Guideline 3.1.1 — no external IAP bypass).
public struct StreamEntitlementPolicy: Sendable {
    public static let freePresetLimit = 1
    public static let proPresetLimit = 24

    public static let monthlyProductID = "org.armbridge.stream.pro.monthly"
    public static let annualProductID = "org.armbridge.stream.pro.annual"

    public let activeTier: StreamSubscriptionTier

    public init(activeTier: StreamSubscriptionTier) {
        self.activeTier = activeTier
    }

    public var isPro: Bool {
        activeTier == .proMonthly || activeTier == .proAnnual
    }

    public var maxPresetCount: Int {
        isPro ? Self.proPresetLimit : Self.freePresetLimit
    }

    public func allows(_ feature: StreamFeatureGate) -> Bool {
        switch feature {
        case .localLanStreaming, .singleTouchPreset:
            return true
        case .unlimitedTouchPresets, .highRefresh120HzHDR, .encryptedCloudLayoutSync, .customMacroChords:
            return isPro
        }
    }

    public func effectiveVideoConfig(requested: StreamVideoConfig) -> StreamVideoConfig {
        if isPro {
            return requested
        }
        return StreamVideoConfig(
            width: min(requested.width, 1920),
            height: min(requested.height, 1080),
            fps: 60,
            bitrateKbps: min(requested.bitrateKbps, 30_000),
            codec: requested.codec,
            hdrEnabled: false
        )
    }
}
