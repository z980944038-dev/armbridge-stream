import Foundation
import Testing
@testable import StreamCore

@Suite("ArmBridge Stream Clean-Room Core Tests")
struct StreamCoreTests {
    @Test("HUD placement clamps normalized coordinates, scale, and opacity")
    func hudPlacementClamping() {
        let p = HUDControlPlacement(
            id: "test",
            kind: .virtualJoystick,
            normalizedX: -0.5,
            normalizedY: 1.9,
            scale: 9.0,
            opacity: 0.01
        )
        #expect(p.normalizedX == 0.02)
        #expect(p.normalizedY == 0.98)
        #expect(p.scale == 2.0)
        #expect(p.opacity == 0.15)
    }

    @Test("Default compact preset round-trips within 256 KiB cloud slot contract")
    func presetCloudSlotRoundTrip() throws {
        let preset = HUDLayoutPreset.defaultCompactPreset()
        #expect(preset.controls.count == 5)
        let data = try preset.encodeForCloudSlot()
        #expect(data.count < 8_192)
        let decoded = try HUDLayoutPreset.decodeFromCloudSlot(data)
        #expect(decoded == preset)
    }

    @Test("Clean-room pairing derives deterministic SHA-256 PIN digest and certificate fingerprint")
    func cleanRoomPairingFlow() throws {
        var coord = CleanRoomPairingCoordinator(clientDeviceID: "unit-test-device")
        let salt = Data(repeating: 0xAB, count: 16)
        let digest = try coord.beginPairing(pin: "4829", salt: salt)
        #expect(digest.count == 32)
        if case let .pinChallengeReady(pin, saltHex) = coord.state {
            #expect(pin == "4829")
            #expect(saltHex.count == 32)
        } else {
            Issue.record("Expected pinChallengeReady state")
        }

        let fp = try coord.completePairing(serverCertificateDER: Data([0x30, 0x82, 0x01, 0x0A]))
        #expect(fp.count == 64)
        #expect(coord.state == .paired(hostFingerprintHex: fp))
    }

    @Test("Input wire encoder serializes keyboard and relative pointer events deterministically")
    func inputWireEncoding() {
        let keyDown = RemoteInputWireEncoder.encode(.keyDown(hidUsage: 0x0004, modifiers: 0x02))
        #expect(Array(keyDown) == [0x01, 0x00, 0x04, 0x02])

        let move = RemoteInputWireEncoder.encode(.pointerRelativeMove(dx: -12, dy: 25))
        #expect(move.count == 5)
        #expect(move[0] == 0x03)

        let click = RemoteInputWireEncoder.encode(.pointerButton(buttonIndex: 1, pressed: true))
        #expect(Array(click) == [0x04, 0x01, 0x01])
    }

    @Test("StoreKit 2 entitlement policy enforces Free vs Pro gates cleanly")
    func entitlementGates() {
        let free = StreamEntitlementPolicy(activeTier: .free)
        #expect(free.allows(.localLanStreaming))
        #expect(free.allows(.singleTouchPreset))
        #expect(!free.allows(.unlimitedTouchPresets))
        #expect(!free.allows(.highRefresh120HzHDR))
        #expect(!free.allows(.encryptedCloudLayoutSync))
        #expect(free.maxPresetCount == 1)

        let req = StreamVideoConfig(width: 2560, height: 1440, fps: 120, bitrateKbps: 60_000, codec: .hevc, hdrEnabled: true)
        let clamped = free.effectiveVideoConfig(requested: req)
        #expect(clamped.fps == 60)
        #expect(clamped.width == 1920)
        #expect(!clamped.hdrEnabled)

        let pro = StreamEntitlementPolicy(activeTier: .proAnnual)
        #expect(pro.allows(.unlimitedTouchPresets))
        #expect(pro.allows(.highRefresh120HzHDR))
        #expect(pro.allows(.encryptedCloudLayoutSync))
        #expect(pro.effectiveVideoConfig(requested: req) == req)
    }
}
