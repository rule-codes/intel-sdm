// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "intel-x86-standard",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "X86 Standard",
            targets: ["X86 Standard"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cpu", branch: "main", traits: ["BinarySerializer"]),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
    ],
    targets: [
        .target(
            name: "x86 Shims",
            dependencies: []
        ),
        .target(
            name: "X86 Standard",
            dependencies: [
                .target(name: "x86 Shims"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .testTarget(
            name: "X86 Standard Tests",
            dependencies: [
                .target(name: "X86 Standard")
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
