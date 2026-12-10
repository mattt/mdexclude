// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "mdexclude",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "mdexclude", targets: ["mdexclude"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.8.0")
    ],
    targets: [
        .target(name: "SpotlightPrivacy"),
        .executableTarget(
            name: "mdexclude",
            dependencies: [
                "SpotlightPrivacy",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        .testTarget(
            name: "SpotlightPrivacyTests",
            dependencies: ["SpotlightPrivacy"]
        ),
    ]
)
