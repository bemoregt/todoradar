// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TodoRadar",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "TodoRadar",
            path: "Sources/TodoRadar"
        )
    ]
)
