// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "DesignKit",
    platforms: [.iOS("26.0")],
    products: [
        // Single product bundling all three modules. Consumers `import DesignTokens`,
        // `import DesignSupport`, `import DesignComponents` as needed.
        .library(
            name: "DesignKit",
            targets: ["DesignTokens", "DesignSupport", "DesignComponents"]
        ),
    ],
    targets: [
        // Foundation: colors, spacing, typography, animation, modifiers. No dependencies.
        .target(
            name: "DesignTokens",
            resources: [.process("Resources/Fonts")]
        ),
        // Portable infrastructure: formatters, haptics, icon abstraction, IconView, and the
        // Phosphor symbol catalog (Resources/Symbols.xcassets, scripts/build_symbols.py).
        .target(
            name: "DesignSupport",
            dependencies: ["DesignTokens"],
            resources: [.process("Resources")]
        ),
        // Pure presentation components built on Tokens + Support. The Metal shaders ship
        // compiled (Shaders/build.sh), so consumers need no Metal Toolchain.
        .target(
            name: "DesignComponents",
            dependencies: ["DesignTokens", "DesignSupport"],
            resources: [.copy("Resources/Shaders")]
        ),

        // Unit tests (swift-testing) for the logic behind the views: formatting, the
        // expression evaluator, the calculator model. Moved here from Tenra with the code.
        .testTarget(
            name: "DesignSupportTests",
            dependencies: ["DesignSupport"],
            // Full templates of a few Phosphor icons (scripts/build_symbols.py).
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "DesignComponentsTests",
            dependencies: ["DesignComponents", "DesignSupport", "DesignTokens"]
        ),
    ],
    swiftLanguageModes: [.v5]
)
