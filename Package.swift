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
    targets: [
        // Features: TCA reducers and views. Domain and DesignSystem only.
        .target(name: "ChatFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),
        .target(name: "LibraryFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),
        .target(name: "ModelsFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),
        .target(name: "SettingsFeature", dependencies: ["Domain", "DesignSystem"], swiftSettings: mainActor),

        // Domain reaches Inference and ModelDelivery through witnesses, not
        // imports. LedgerKit joins when M0 pins it (D-27).
        .target(name: "Domain", swiftSettings: strict),
        .target(name: "Inference", swiftSettings: strict),
        .target(name: "Storage", swiftSettings: strict),
        .target(name: "ModelDelivery", dependencies: ["NetworkEgress"], swiftSettings: strict),
        .target(name: "NetworkEgress", swiftSettings: strict),
        .target(name: "DesignSystem", swiftSettings: mainActor),

        // Spikes behind flags. No production module may depend on Labs.
        .target(name: "Labs", swiftSettings: strict),

        .testTarget(name: "DomainTests", dependencies: ["Domain"], swiftSettings: strict),
    ],
    swiftLanguageModes: [.v6]
)
