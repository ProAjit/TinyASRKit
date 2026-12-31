// swift-tools-version: 5.9
// Copyright (c) 2026 ProAjit
import PackageDescription

let package = Package(
    name: "TinyASRKit",
    platforms: [.iOS(.v16)],
    products: [.library(name: "TinyASRKit", targets: ["TinyASRKit"])],
    targets: [
        .binaryTarget(name: "CTinyASR", url: "https://github.com/ProAjit/TinyASRKit/releases/download/1.0.0/TinyASR.xcframework.zip", checksum: "f9a9d93ffd111a9400249f91dcb504428e33860025204a43d90f191513b9c0fc"),
        .target(name: "TinyASRKit", dependencies: ["CTinyASR"], resources: [.copy("Resources")])
    ]
)
