// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "XYZWaveAndVoice",
    platforms: [.iOS(.v18)],
    products: [.library(name: "XYZWaveAndVoice", targets: ["XYZWaveAndVoice"])],
    dependencies: [],
    targets: [.target(
        name: "XYZWaveAndVoice",
        dependencies: [],
        path: "XYZWaveAndVoice/Sources",
        swiftSettings: [.defaultIsolation(MainActor.self)]
    ), .testTarget(name: "XYZWaveAndVoiceTests", dependencies: ["XYZWaveAndVoice"])],
    swiftLanguageModes: [.v6]
)
