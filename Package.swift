// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Antistress",
    defaultLocalization: "vi",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Antistress",
            targets: ["Antistress"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Antistress",
            dependencies: [],
            path: "Antistress",
            exclude: ["Info.plist"],
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
