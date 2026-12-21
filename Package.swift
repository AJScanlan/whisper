// swift-tools-version: 6.4

// One target per module in Docs/ARCHITECTURE.md. Each target's dependencies
// follow that table's "may depend on" column, so the build itself refuses a
// forbidden module dependency (NFR-8). Compiler settings are D-32.

import PackageDescription

/// Settings every target gets: warnings fail the build, and the two
/// "approachable concurrency" upcoming features are on.
let strict: [SwiftSetting] = [
    .treatAllWarnings(as: .error),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

/// UI modules run on the main actor unless a declaration says otherwise.
let mainActor: [SwiftSetting] = strict + [.defaultIsolation(MainActor.self)]

let package = Package(
    name: "Whisper",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "ChatFeature", targets: ["ChatFeature"]),
        .library(name: "LibraryFeature", targets: ["LibraryFeature"]),
        .library(name: "ModelsFeature", targets: ["ModelsFeature"]),
        .library(name: "SettingsFeature", targets: ["SettingsFeature"]),
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "Inference", targets: ["Inference"]),
        .library(name: "Storage", targets: ["Storage"]),
        .library(name: "ModelDelivery", targets: ["ModelDelivery"]),
        .library(name: "NetworkEgress", targets: ["NetworkEgress"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Labs", targets: ["Labs"]),
    ],
    dependencies: [
        // Up to the next minor: before 1.0, a minor release may break the
        // event format, and taking LedgerKit 0.2 is its own change (D-27).
        .package(url: "https://github.com/AJScanlan/LedgerKit.git", .upToNextMinor(from: "0.1.0")),
        // TCA (D-17) stays on 1.x. The trait flags APIs that 2.0 removes, so
        // the eventual migration is mechanical (PROCESS.md).
        .package(
            url: "https://github.com/pointfreeco/swift-composable-architecture.git",
            from: "1.27.0",
            traits: ["ComposableArchitecture2Deprecations"]
        ),
    ],
    targets: [
        // Features: TCA reducers and views. Domain, DesignSystem and TCA only.
        // Each feature declares its own TCA client; Domain stays TCA-free (D-35).
        .target(
            name: "ChatFeature",
            dependencies: [
                "Domain",
                "DesignSystem",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ],
            swiftSettings: mainActor
        ),
        .target(name: "LibraryFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),
        .target(name: "ModelsFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),
        .target(name: "SettingsFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),

        // Domain reaches Inference and ModelDelivery through witnesses, not
        // imports. LedgerKit is its one direct dependency (D-14).
        .target(
            name: "Domain",
            dependencies: [.product(name: "LedgerKit", package: "LedgerKit")],
            swiftSettings: strict
        ),
        .target(name: "Inference", swiftSettings: strict),
        .target(name: "Storage", swiftSettings: strict),
        .target(name: "ModelDelivery", dependencies: ["NetworkEgress"], swiftSettings: strict),
        .target(name: "NetworkEgress", swiftSettings: strict),
        .target(name: "DesignSystem", swiftSettings: mainActor),

        // Spikes behind flags. No production module may depend on Labs.
        .target(name: "Labs", swiftSettings: strict),

        // Only tests get Understudy's scripted model (VR-1), so no shipping
        // target can reach it.
        .testTarget(
            name: "DomainTests",
            dependencies: [
                "Domain",
                .product(name: "LedgerKit", package: "LedgerKit"),
                .product(name: "Understudy", package: "LedgerKit"),
            ],
            swiftSettings: strict
        ),

        // Reducer tests stub ChatClient. The live client's test runs a real
        // in-memory store, so it needs Understudy's scripted model (VR-1).
        .testTarget(
            name: "ChatFeatureTests",
            dependencies: [
                "ChatFeature",
                "Domain",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "Understudy", package: "LedgerKit"),
            ],
            swiftSettings: mainActor
        ),

        // Storage's location tests work on temporary directories, so they need
        // nothing but Storage.
        .testTarget(name: "StorageTests", dependencies: ["Storage"], swiftSettings: strict),

        // The system model's identity needs nothing but Inference.
        .testTarget(name: "InferenceTests", dependencies: ["Inference"], swiftSettings: strict),
    ],
    swiftLanguageModes: [.v6]
)
