import CryptoKit
import Foundation

public struct StreamHostEndpoint: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let displayName: String
    public let hostAddress: String
    public let controlPort: UInt16
    public let serviceType: String

    public init(
        id: String,
        displayName: String,
        hostAddress: String,
        controlPort: UInt16 = 47984,
        serviceType: String = "_nvstream._tcp"
    ) {
        self.id = id
        self.displayName = displayName
        self.hostAddress = hostAddress
        self.controlPort = controlPort
        self.serviceType = serviceType
    }
}

public enum VideoCodecChoice: String, Codable, Sendable {
    case h264
    case hevc
}

public struct StreamVideoConfig: Codable, Equatable, Sendable {
    public let width: Int
    public let height: Int
    public let fps: Int
    public let bitrateKbps: Int
    public let codec: VideoCodecChoice
    public let hdrEnabled: Bool

    public init(
        width: Int = 1920,
        height: Int = 1080,
        fps: Int = 60,
        bitrateKbps: Int = 20_000,
        codec: VideoCodecChoice = .hevc,
        hdrEnabled: Bool = false
    ) {
        self.width = max(640, min(3840, width))
        self.height = max(360, min(2160, height))
        self.fps = fps >= 120 ? 120 : 60
        self.bitrateKbps = max(2_000, min(150_000, bitrateKbps))
        self.codec = codec
        self.hdrEnabled = hdrEnabled
    }
}

public enum PairingState: Equatable, Sendable {
    case idle
    case pinChallengeReady(pin: String, saltHex: String)
    case paired(hostFingerprintHex: String)
    case failed(reason: String)
}

/// 100% clean-room local-host TLS/PIN pairing coordinator using Apple CryptoKit.
public struct CleanRoomPairingCoordinator: Sendable {
    public private(set) var state: PairingState = .idle
    public let clientDeviceID: String

    public init(clientDeviceID: String = UUID().uuidString) {
        self.clientDeviceID = clientDeviceID
    }

    public mutating func beginPairing(pin: String, salt: Data) throws -> Data {
        guard pin.count == 4, pin.allSatisfy(\.isNumber), salt.count == 16 else {
            state = .failed(reason: "PIN must be 4 digits and salt must be 16 bytes")
            throw PairingError.invalidPinOrSalt
        }
        let saltHex = salt.map { String(format: "%02x", $0) }.joined()
        state = .pinChallengeReady(pin: pin, saltHex: saltHex)
        var material = Data()
        material.append(salt)
        material.append(Data(pin.utf8))
        let digest = SHA256.hash(data: material)
        return Data(digest)
    }

    public mutating func completePairing(serverCertificateDER: Data) throws -> String {
        guard !serverCertificateDER.isEmpty else {
            state = .failed(reason: "Empty server certificate")
            throw PairingError.invalidCertificate
        }
        let fingerprint = SHA256.hash(data: serverCertificateDER)
            .map { String(format: "%02x", $0) }
            .joined()
        state = .paired(hostFingerprintHex: fingerprint)
        return fingerprint
    }
}

public enum PairingError: Error, Equatable, Sendable {
    case invalidPinOrSalt
    case invalidCertificate
}

public enum RemoteInputEvent: Equatable, Sendable {
    case keyDown(hidUsage: UInt16, modifiers: UInt8)
    case keyUp(hidUsage: UInt16, modifiers: UInt8)
    case pointerRelativeMove(dx: Int16, dy: Int16)
    case pointerButton(buttonIndex: UInt8, pressed: Bool)
}

/// Compact deterministic wire encoder for clean-room low-latency input transport.
public enum RemoteInputWireEncoder {
    public static func encode(_ event: RemoteInputEvent) -> Data {
        var out = Data()
        switch event {
        case let .keyDown(usage, mods):
            out.append(0x01)
            out.append(UInt8((usage >> 8) & 0xFF))
            out.append(UInt8(usage & 0xFF))
            out.append(mods)
        case let .keyUp(usage, mods):
            out.append(0x02)
            out.append(UInt8((usage >> 8) & 0xFF))
            out.append(UInt8(usage & 0xFF))
            out.append(mods)
        case let .pointerRelativeMove(dx, dy):
            out.append(0x03)
            let ux = UInt16(bitPattern: dx)
            let uy = UInt16(bitPattern: dy)
            out.append(UInt8((ux >> 8) & 0xFF))
            out.append(UInt8(ux & 0xFF))
            out.append(UInt8((uy >> 8) & 0xFF))
            out.append(UInt8(uy & 0xFF))
        case let .pointerButton(index, pressed):
            out.append(0x04)
            out.append(index)
            out.append(pressed ? 0x01 : 0x00)
        }
        return out
    }
}
