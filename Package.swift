// swift-tools-version: 6.0
// Staquia: short strings that keep the order of a list, the Swift version of the JavaScript, Rust, Python, C# and
// Java libraries (the same positions for the same operations).
import PackageDescription

let package = Package(
    name: "Staquia",
    // Swift concurrency (the task-local noise seed) needs these versions
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6), .macCatalyst(.v13), .visionOS(.v1)],
    products: [
        .library(name: "NonaStaquia", targets: ["NonaStaquia"]),
    ],
    targets: [
        // No package dependencies (Foundation only for the lock of the noise state)
        .target(name: "NonaStaquia"),
        .testTarget(
            name: "StaquiaTests",
            dependencies: ["NonaStaquia"],
            // Read from disk with #filePath, not bundled
            exclude: ["Fixtures"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
