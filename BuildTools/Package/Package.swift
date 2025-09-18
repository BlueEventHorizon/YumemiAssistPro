// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "BuildToolsPackage",
    dependencies: [
        .package(url: "https://github.com/nicklockwood/SwiftFormat", exact: "0.56.3"),
        .package(url: "https://github.com/realm/SwiftLint.git", exact: "0.59.1"),
    ],
    targets: [
        .target(name: "Package", path: "")
    ]
)
