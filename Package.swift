// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Afterlid",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "AfterlidCore"),
        .target(name: "AfterlidSystem", dependencies: ["AfterlidCore"]),
        .executableTarget(name: "Afterlid", dependencies: ["AfterlidCore", "AfterlidSystem"]),
        .testTarget(name: "AfterlidCoreTests", dependencies: ["AfterlidCore"]),
    ]
)
