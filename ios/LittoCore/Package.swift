// swift-tools-version: 5.9
import PackageDescription

// Regras de negócio do Litto, sem UI e sem banco: funcionam em qualquer plataforma
// e são testadas com `swift test`.
let package = Package(
    name: "LittoCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "LittoCore", targets: ["LittoCore"])],
    targets: [
        .target(name: "LittoCore"),
        .testTarget(name: "LittoCoreTests", dependencies: ["LittoCore"]),
    ]
)
