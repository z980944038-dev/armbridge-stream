#if os(iOS)
import SwiftUI
import StreamCore

@main
struct ArmBridgeStreamApp: App {
    @State private var preset = HUDLayoutPreset.defaultCompactPreset()
    @State private var pointerMode = false
    @State private var policy = StreamEntitlementPolicy(activeTier: .free)

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List {
                    Section("Own-PC Remote Workbench (App Store 4.2.7)") {
                        Text("Connect exclusively to your own LAN PC running a compatible local streaming host. No cloud rental or third-party catalog.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Section("Touch HUD Preset") {
                        Text(preset.name)
                        Toggle("Standalone Pointer Mode", isOn: $pointerMode)
                        Text("Controls configured: \(preset.controls.count) · Max presets: \(policy.maxPresetCount)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("ArmBridge Stream")
            }
        }
    }
}
#endif
