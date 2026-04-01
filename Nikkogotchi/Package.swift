// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Nikkogotchi",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "Nikkogotchi",
            dependencies: [],
            path: "Sources"
        ),
        .testTarget(
            name: "NikkogotchiTests",
            dependencies: ["Nikkogotchi"],
            path: "Tests"
        )
    ]
)
