// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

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
            targets: ["RxReachability"])
    ],
    dependencies: [
        .package(url: "https://github.com/ReactiveX/RxSwift", from: "6.0.0"),
        // 5.2.4 is the first release with a complete privacy manifest (PrivacyInfo.xcprivacy).
        .package(url: "https://github.com/ashleymills/Reachability.swift", from: "5.2.4")
    ],
    targets: [
        .target(
            name: "RxReachability",
            dependencies: [
                .product(name: "RxSwift", package: "RxSwift"),
                .product(name: "RxCocoa", package: "RxSwift"),
                .product(name: "Reachability", package: "Reachability.swift")
            ]),
        .testTarget(
            name: "RxReachabilityTests",
            dependencies: [
                "RxReachability",
                .product(name: "RxBlocking", package: "RxSwift")
            ])
    ]
)
