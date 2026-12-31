// swift-tools-version: 5.9
// Copyright (c) 2026 ProAjit
import PackageDescription

let package = Package(
    name: "TinyASRKit",
    platforms: [.iOS(.v16)],
    products: [.library(name: "TinyASRKit", targets: ["TinyASRKit"])],
    targets: [
        .binaryTarget(name: "CTinyASR", url: "https://github.com/ProAjit/TinyASRKit/releases/download/1.0.0/TinyASR.xcframework.zip", checksum: "38992b3d171ef8f8198cb3227f82e56284b5bb5cee6b6061781fd73d72f0ffc4"),
        .target(name: "TinyASRKit", dependencies: ["CTinyASR"], resources: [.copy("Resources")])
    ]
)
