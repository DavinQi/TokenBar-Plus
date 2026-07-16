// swift-tools-version: 6.0
import Foundation
import PackageDescription

// Detect whether the active macOS SDK includes Liquid Glass APIs (macOS 26+).
// Xcode 16.x / SDK 15.x cannot type-check `.glassEffect` even behind `#available`.
func macosSDKMajorVersion() -> Int {
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    task.arguments = ["--sdk", "macosx", "--show-sdk-version"]
    let pipe = Pipe()
    task.standardOutput = pipe
    task.standardError = FileHandle.nullDevice
    do {
        try task.run()
        task.waitUntilExit()
    } catch {
        return 0
    }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    let text = String(data: data, encoding: .utf8)?
        .trimmingCharacters(in: .whitespacesAndNewlines) ?? "0"
    return Int(text.split(separator: ".").first.map(String.init) ?? "0") ?? 0
}

let hasLiquidGlassSDK = macosSDKMajorVersion() >= 26

// The Rust staticlib must be built first: `cargo build --release` (or `make`).
// `swift build` must run from the repo root so the relative -L path resolves.
let package = Package(
    name: "TokenBar",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.6.0"),
    ],
    targets: [
        .target(name: "CTB", path: "Sources/CTB"),
        .target(
            name: "TokenBarCore",
            dependencies: ["CTB"],
            path: "Sources/TokenBarCore"
        ),
        .executableTarget(
            name: "TokenBar",
            dependencies: [
                "TokenBarCore",
                .product(name: "Sparkle", package: "Sparkle"),
            ],
            path: "Sources/TokenBar",
            resources: [
                .process("Resources/Localizable.xcstrings"),
                .copy("Resources/agent-icons"),
                .copy("Resources/anim-cat2"),
                .copy("Resources/anim-cat2-light"),
                .copy("Resources/anim-parrot"),
                .copy("Resources/anim-parrot-light"),
            ],
            swiftSettings: tokenBarSwiftSettings,
            linkerSettings: rustLinkerSettings
        ),
    ]
)

var tokenBarSwiftSettings: [SwiftSetting] {
    var settings: [SwiftSetting] = []
    if hasLiquidGlassSDK {
        settings.append(.define("TOKENBAR_LIQUID_GLASS"))
    }
    // Pre-macOS-26 SDKs (e.g. Xcode 16.2) surface many MainActor isolation
    // errors that CI's newer toolchain accepts. Keep Swift 5 mode there so
    // local smoke/selftest remains possible; CI keeps default Swift 6.
    if !hasLiquidGlassSDK {
        settings.append(.swiftLanguageMode(.v5))
    }
    return settings
}

// The Rust staticlib must already exist (cargo build --release) and the link
// must run from the repo root for the relative -L path to resolve.
var rustLinkerSettings: [LinkerSetting] {
    [
        .unsafeFlags(["-L", "target/release", "-ltb_core_ffi"]),
        // Sparkle.framework rides in Contents/Frameworks inside the .app.
        .unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"]),
        .linkedFramework("Security"),
        .linkedFramework("SystemConfiguration"),
        .linkedFramework("CoreFoundation"),
        .linkedLibrary("c++"),
        .linkedLibrary("resolv"),
    ]
}
