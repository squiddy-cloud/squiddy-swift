// swift-tools-version:5.9
// The Squiddy SDK 0.5.0 for iOS: the Swift layer (module Squiddy, the one apps import) over the Kotlin framework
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
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.5.0/SquiddyCore.xcframework.zip",
            checksum: "30499c5216384f4bcd33ec176ce4d1c14ff29c684737cf31b81b61caa271f1ea"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
