// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "microsoft-azure-storage",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Microsoft Azure Storage", targets: ["Microsoft Azure Storage"]),
        .library(name: "Microsoft Azure Storage HTTP Client", targets: ["Microsoft Azure Storage HTTP Client"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Microsoft Azure Storage HTTP Client: an http-client that signs each request with an account's Shared Key, or sends a shared access signature")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/microsoft-azure", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: ["Gregorian"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2104", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
    ],
    targets: [
        .target(
            name: "Microsoft Azure Storage",
            dependencies: [
                .product(name: "Microsoft Azure", package: "microsoft-azure"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "HTTP", package: "http"),
                .product(name: "IETF RFC 2104", package: "ietf-rfc-2104"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Microsoft Azure Storage HTTP Client",
            dependencies: [
                .target(name: "Microsoft Azure Storage"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .testTarget(
            name: "Microsoft Azure Storage Tests",
            dependencies: [
                .target(name: "Microsoft Azure Storage"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "HTTP", package: "http"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Microsoft Azure Storage HTTP Client Tests",
            dependencies: [
                .target(name: "Microsoft Azure Storage"),
                .target(name: "Microsoft Azure Storage HTTP Client"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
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
