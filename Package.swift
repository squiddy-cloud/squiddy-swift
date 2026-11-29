// swift-tools-version:5.9
// The Squiddy SDK 0.6.0 for iOS: the Swift layer (module Squiddy, the one apps import) over the Kotlin framework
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
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.6.0/SquiddyCore.xcframework.zip",
            checksum: "7921d13310e7965b407789bd9edfe7f98b8fd55f6b6ea2dff09f675b072a7510"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
