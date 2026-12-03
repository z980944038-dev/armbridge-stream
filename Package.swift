// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ArmBridgeStream",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "StreamCore", targets: ["StreamCore"]),
    ],
    targets: [
        .target(
            name: "StreamCore",
            path: "Sources/StreamCore"
        ),
        .testTarget(
            name: "StreamCoreTests",
            dependencies: ["StreamCore"],
            path: "Tests/StreamCoreTests"
        ),
    ]
)
