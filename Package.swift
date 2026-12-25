// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-5892",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 5892", targets: ["IETF RFC 5892"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/unicode-normalization", branch: "main"),
        .package(url: "https://github.com/rule-codes/unicode-ucd", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 5892",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Unicode Normalization", package: "unicode-normalization"),
                .product(name: "Unicode UCD", package: "unicode-ucd"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5892 Tests",
            dependencies: [
                .target(name: "IETF RFC 5892")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
