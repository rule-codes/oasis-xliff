// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "oasis-xliff",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "OASIS XLIFF", targets: ["OASIS XLIFF"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/oasis-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-bcp-47", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3987", branch: "main"),
    ],
    targets: [
        .target(
            name: "OASIS XLIFF",
            dependencies: [
                .product(name: "Product Macro", package: "product"),
                .product(name: "OASIS", package: "oasis-publications"),
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "IETF BCP 47", package: "ietf-bcp-47"),
                .product(name: "IETF RFC 3987", package: "ietf-rfc-3987"),
            ]
        ),
        .testTarget(
            name: "OASIS XLIFF Tests",
            dependencies: [
                .target(name: "OASIS XLIFF")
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
