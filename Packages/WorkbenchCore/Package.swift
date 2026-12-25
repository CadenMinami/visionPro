// swift-tools-version: 6.2
import PackageDescription

// The app's plain logic lives here, away from anything that needs a headset.
// That lets `swift test` check it on the Mac in a couple of seconds.
let package = Package(
    name: "WorkbenchCore",
    platforms: [.visionOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "WorkbenchCore", targets: ["WorkbenchCore"]),
    ],
    targets: [
        .target(name: "WorkbenchCore"),
        .testTarget(name: "WorkbenchCoreTests", dependencies: ["WorkbenchCore"]),
    ]
)
