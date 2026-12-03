# ArmBridge Stream (Clean-Room App Store Touch Remote MVP)

**ArmBridge Stream** is a 100% clean-room iOS / iPadOS low-latency remote desktop & custom touch-controller workbench for connecting exclusively to the user's own LAN/self-hosted PC (compliant with Apple App Store Guidelines 4.2.7 & 3.1.1).

## Core Architecture & Legal Cleanliness
- **Zero Copyleft / Clean-Room Only**: Built strictly on Apple native frameworks (`SwiftUI`, `Network`, `CryptoKit`, `VideoToolbox`, `StoreKit`). Contains zero copyleft code and zero third-party game trademarks or assets.
- **Original Dark-Glass Touch HUD (`TouchHUDModel`)**: Virtual joystick, 3x3 + 1x3 radial/grid action pad, standalone external pointer/mouse toggle, drag-and-scale layout editor, and JSON slot sync compatible with `armbridge-pro-cloud` (`<= 256 KiB` encrypted sync).
- **StoreKit 2 Native Monetization**: Eligible for the Apple Small Business Program (15% IAP fee). Free tier includes full local PC connection, base touch overlay, and 1 layout preset; Pro unlocks unlimited presets, 120Hz HDR decode config, chord bindings, and encrypted cloud layout sync.

## Verify Locally
```bash
swift test
bash scripts/check-stream-compliance.sh
```
