// swift-tools-version:5.9
// The Squiddy SDK 0.3.0 for iOS: the Swift layer (module Squiddy, the one apps import) over the Kotlin framework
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
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.3.0/SquiddyCore.xcframework.zip",
            checksum: "64d350cb9800343c01a8f2c5fb248e7d9e3c52cf602f91ad3320931150ed2ebf"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
