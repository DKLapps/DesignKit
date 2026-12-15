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
        // The Phosphor symbol catalog (8.30.0, about 21 MB compiled), apart so that only the
        // targets that set `DesignKitTheme.symbols = .phosphor` carry it: an app adds this
        // product to its app target and to each extension that turns Phosphor on.
        .library(
            name: "DesignKitPhosphor",
            targets: ["DesignKitPhosphor"]
        ),
    ],
    targets: [
        // Foundation: colors, spacing, typography, animation, modifiers. No dependencies.
        .target(
            name: "DesignTokens",
            resources: [.process("Resources/Fonts")]
        ),
        // Portable infrastructure: formatters, haptics, icon abstraction, IconView, and
        // DesignKitSymbols (which Phosphor symbol draws an Apple name, from the generated table).
        .target(
            name: "DesignSupport",
            dependencies: ["DesignTokens"]
        ),
        // The Phosphor catalog itself (Resources/Symbols.xcassets, scripts/build_symbols.py).
        // Nothing depends on it: DesignKitSymbols finds its bundle by name when an app links it.
        .target(
            name: "DesignKitPhosphor",
            resources: [.process("Resources")]
        ),
        // Pure presentation components built on Tokens + Support. The Metal shaders ship
        // compiled (Shaders/build.sh), so consumers need no Metal Toolchain.
        .target(
            name: "DesignComponents",
            dependencies: ["DesignTokens", "DesignSupport"],
            // Symbols.xcassets: CreatureGlyph as a symbol (scripts/build_creature_symbol.py).
            resources: [.copy("Resources/Shaders"), .process("Resources/Symbols.xcassets")]
        ),

        // Unit tests (swift-testing) for the logic behind the views: formatting, the
        // expression evaluator, the calculator model. Moved here from Tenra with the code.
        .testTarget(
            name: "DesignSupportTests",
            dependencies: ["DesignSupport", "DesignKitPhosphor"],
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
