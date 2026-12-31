// swift-tools-version: 5.9
// Copyright (c) 2026 ProAjit
import PackageDescription

let package = Package(
    name: "TinyASRKit",
    platforms: [.iOS(.v16)],
    products: [.library(name: "TinyASRKit", targets: ["TinyASRKit"])],
    targets: [
        .binaryTarget(name: "CTinyASR", path: "TinyASR.xcframework"),
        .target(name: "TinyASRKit", dependencies: ["CTinyASR"], resources: [.copy("Resources")])
    ]
)
