import Foundation

public enum HUDControlKind: String, Codable, Sendable, CaseIterable {
    case virtualJoystick
    case actionGrid3x3
    case utilityStrip1x3
    case externalPointerToggle
    case quickMenuToggle
    case customChordPad
}

public struct HUDControlPlacement: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let kind: HUDControlKind
    public var normalizedX: Double
    public var normalizedY: Double
    public var scale: Double
    public var opacity: Double
    public var keyBinding: String
    public var visible: Bool

    public init(
        id: String,
        kind: HUDControlKind,
        normalizedX: Double,
        normalizedY: Double,
        scale: Double = 1.0,
        opacity: Double = 0.85,
        keyBinding: String = "",
        visible: Bool = true
    ) {
        self.id = id
        self.kind = kind
        self.normalizedX = Self.clamp(normalizedX, min: 0.02, max: 0.98)
        self.normalizedY = Self.clamp(normalizedY, min: 0.02, max: 0.98)
        self.scale = Self.clamp(scale, min: 0.5, max: 2.0)
        self.opacity = Self.clamp(opacity, min: 0.15, max: 1.0)
        self.keyBinding = keyBinding
        self.visible = visible
    }

    public static func clamp(_ value: Double, min lo: Double, max hi: Double) -> Double {
        Swift.max(lo, Swift.min(hi, value))
    }
}

public struct HUDLayoutPreset: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public var name: String
    public var schemaVersion: Int
    public var updatedAtUnix: Int64
    public var controls: [HUDControlPlacement]

    public init(
        id: String,
        name: String,
        schemaVersion: Int = 1,
        updatedAtUnix: Int64 = Int64(Date().timeIntervalSince1970),
        controls: [HUDControlPlacement]
    ) {
        self.id = id
        self.name = name
        self.schemaVersion = schemaVersion
        self.updatedAtUnix = updatedAtUnix
        self.controls = controls
    }

    public static func defaultCompactPreset() -> HUDLayoutPreset {
        HUDLayoutPreset(
            id: "default-compact",
            name: "Default Touch Workbench",
            controls: [
                HUDControlPlacement(id: "joy-move", kind: .virtualJoystick, normalizedX: 0.14, normalizedY: 0.76, scale: 1.0, opacity: 0.85, keyBinding: "WASD"),
                HUDControlPlacement(id: "grid-main", kind: .actionGrid3x3, normalizedX: 0.84, normalizedY: 0.72, scale: 1.0, opacity: 0.88, keyBinding: "1-9"),
                HUDControlPlacement(id: "strip-util", kind: .utilityStrip1x3, normalizedX: 0.84, normalizedY: 0.44, scale: 0.95, opacity: 0.85, keyBinding: "Q,E,R"),
                HUDControlPlacement(id: "btn-pointer", kind: .externalPointerToggle, normalizedX: 0.89, normalizedY: 0.10, scale: 1.0, opacity: 0.92, keyBinding: "MOUSE_TOGGLE"),
                HUDControlPlacement(id: "btn-menu", kind: .quickMenuToggle, normalizedX: 0.95, normalizedY: 0.10, scale: 1.0, opacity: 0.92, keyBinding: "MENU"),
            ]
        )
    }

    /// Exports a cloud-sync compatible JSON payload constrained to <= 256 KiB (matching armbridge-pro-cloud slot cap).
    public func encodeForCloudSlot() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(self)
        if data.count > 262_144 {
            throw HUDLayoutError.payloadExceedsCloudSlotLimit(data.count)
        }
        return data
    }

    public static func decodeFromCloudSlot(_ data: Data) throws -> HUDLayoutPreset {
        guard data.count <= 262_144 else {
            throw HUDLayoutError.payloadExceedsCloudSlotLimit(data.count)
        }
        let decoded = try JSONDecoder().decode(HUDLayoutPreset.self, from: data)
        guard decoded.schemaVersion == 1 else {
            throw HUDLayoutError.unsupportedSchemaVersion(decoded.schemaVersion)
        }
        return decoded
    }
}

public enum HUDLayoutError: Error, Equatable, Sendable {
    case payloadExceedsCloudSlotLimit(Int)
    case unsupportedSchemaVersion(Int)
}
