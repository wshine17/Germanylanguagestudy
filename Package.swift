// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Lernraum",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS("15.0")
    ],
    products: [
        .library(name: "LernraumKit", targets: ["LernraumKit"]),
        .executable(name: "Lernraum", targets: ["Lernraum"]),
        .executable(name: "LernraumVerify", targets: ["LernraumVerify"])
    ],
    targets: [
        .target(
            name: "LernraumKit",
            path: "Sources/LernraumKit"
        ),
        .executableTarget(
            name: "Lernraum",
            dependencies: ["LernraumKit"],
            path: "Sources/LernraumApp"
        ),
        .executableTarget(
            name: "LernraumVerify",
            dependencies: ["LernraumKit"],
            path: "Sources/LernraumVerify"
        )
    ],
    swiftLanguageVersions: [.v5]
)
