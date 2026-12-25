// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "intel-sdm",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Intel SDM",
            targets: ["Intel SDM"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/intel-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
    ],
    targets: [
        .target(
            name: "x86 Shims",
            dependencies: []
        ),
        .target(
            name: "Intel SDM",
            dependencies: [
                .target(name: "x86 Shims"),
                .product(name: "Intel", package: "intel-publications"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .testTarget(
            name: "Intel SDM Tests",
            dependencies: [
                .target(name: "Intel SDM")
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
