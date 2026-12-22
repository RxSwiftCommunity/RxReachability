// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

var reachabilityDependencies: [Target.Dependency] = [
    .product(name: "RxSwift", package: "RxSwift"),
    .product(name: "Reachability", package: "Reachability.swift")
]

// RxSwift omits RxCocoa from its Linux manifest. Dependabot only resolves
// the dependency graph on Linux. The library still builds on Apple platforms.
#if canImport(Darwin)
reachabilityDependencies.append(.product(name: "RxCocoa", package: "RxSwift"))
#endif

let package = Package(
    name: "RxReachability",
    platforms: [
        .macOS(.v10_13),
        .iOS(.v12),
        .tvOS(.v12),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "RxReachability",
            targets: ["RxReachability"]),
        .library(
            name: "CombineReachability",
            targets: ["CombineReachability"])
    ],
    dependencies: [
        .package(url: "https://github.com/ReactiveX/RxSwift", from: "6.0.0"),
        // 5.2.4 is the first release with a complete privacy manifest (PrivacyInfo.xcprivacy).
        .package(url: "https://github.com/ashleymills/Reachability.swift", from: "5.2.4")
    ],
    targets: [
        .target(
            name: "RxReachability",
            dependencies: reachabilityDependencies),
        .target(name: "CombineReachability"),
        .testTarget(
            name: "RxReachabilityTests",
            dependencies: ["RxReachability"]),
        .testTarget(
            name: "CombineReachabilityTests",
            dependencies: ["CombineReachability"])
    ]
)
