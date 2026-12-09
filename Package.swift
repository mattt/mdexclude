// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "spotlight-privacy",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "spotlight-privacy", targets: ["spotlight-privacy"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.8.0")
    ],
    targets: [
        .target(name: "SpotlightPrivacy"),
        .executableTarget(
            name: "spotlight-privacy",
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
