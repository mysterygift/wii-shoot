// swift-tools-version: 5.9
// Lets the core logic be tested with `swift test`. The app itself is WiiShoot.xcodeproj,
// which compiles the same files from Shared/Core.
import PackageDescription

let package = Package(
    name: "FilmingCore",
    targets: [
        .target(name: "FilmingCore", path: "Shared/Core"),
        .testTarget(name: "FilmingCoreTests", dependencies: ["FilmingCore"]),
    ]
)
