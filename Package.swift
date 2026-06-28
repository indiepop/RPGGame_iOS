// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "RPGGame",
    platforms: [.iOS(.v15)],
    products: [
        .executable(name: "RPGGame", targets: ["RPGGame"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "RPGGame",
            dependencies: [],
            path: "Sources",
            exclude: ["Tests"]
        ),
        .testTarget(
            name: "RPGGameTests",
            dependencies: ["RPGGame"],
            path: "Tests"
        )
    ]
)
