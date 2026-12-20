// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SoundcloudPlayer",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "SoundcloudPlayer",
            targets: ["SoundcloudPlayer"]),
    ],
    targets: [
        .target(
            name: "SoundcloudPlayer",
            path: "./Sources"
        )
    ]
)
