// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "eesti-isikukood-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsEestiIsikukood", targets: ["PublicProjectsEestiIsikukood"]),
    ],
    targets: [
        .target(name: "PublicProjectsEestiIsikukood", path: "implementations/swift/Sources/PublicProjectsEestiIsikukood"),
        .testTarget(name: "PublicProjectsEestiIsikukoodTests", dependencies: ["PublicProjectsEestiIsikukood"], path: "implementations/swift/Tests/PublicProjectsEestiIsikukoodTests"),
    ]
)
