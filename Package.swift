// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "toml",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "TOML", targets: ["TOML"]),
        .library(name: "TOML Standard Library Integration", targets: ["TOML Standard Library Integration"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: ["Gregorian"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main", traits: ["Byte"]),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "TOML",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Text", package: "text"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "TOML Standard Library Integration",
            dependencies: [
                .target(name: "TOML"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3339 Standard Library Integration", package: "ietf-rfc-3339"),
                .product(name: "Text", package: "text"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "TOML Standard Library Integration Tests",
            dependencies: [
                .target(name: "TOML"),
                .target(name: "TOML Standard Library Integration"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3339 Standard Library Integration", package: "ietf-rfc-3339"),
                .product(name: "Text", package: "text"),
            ]
        ),
        .testTarget(
            name: "TOML Tests",
            dependencies: [
                .target(name: "TOML"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Text", package: "text"),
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
