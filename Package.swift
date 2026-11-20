// swift-tools-version:5.9
// The Squiddy SDK 0.2.0 for iOS: the Swift layer (module Squiddy, the one apps import) over the Kotlin framework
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
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.2.0/SquiddyCore.xcframework.zip",
            checksum: "0694f0bf9159ee88807ec6a18e54d7aa868d28cbe04295c216f6039115314f69"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
