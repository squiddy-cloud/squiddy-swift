// swift-tools-version:5.9
// The Squiddy SDK 0.1.0 for iOS: the Swift layer (module Squiddy, the one apps import) over the Kotlin framework
// SquiddyCore, which Swift Package Manager downloads from the release and checks against its checksum.
//
// The release pipeline of the SDK writes this repository at every release: a change made here is replaced by the next.
import PackageDescription

let package = Package(
    name: "Squiddy",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "Squiddy", targets: ["Squiddy"]),
    ],
    targets: [
        .binaryTarget(
            name: "SquiddyCore",
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.1.0/SquiddyCore.xcframework.zip",
            checksum: "ad92e34d2250562c4dfe1ba7750181a9e2565ad1b62c3be19c2aa1eaba1e8e92"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
