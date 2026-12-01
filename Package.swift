// swift-tools-version:5.9
// The Squiddy SDK 0.8.0 for iOS, macOS and tvOS: the Swift layer (module Squiddy, the one apps import) over the
// Kotlin framework SquiddyCore, which Swift Package Manager downloads from the release and checks against its checksum.
//
// The release pipeline of the SDK writes this repository at every release: a change made here is replaced by the next.
import PackageDescription

let package = Package(
    name: "Squiddy",
    platforms: [.iOS(.v15), .macOS(.v12), .tvOS(.v15)],
    products: [
        .library(name: "Squiddy", targets: ["Squiddy"]),
    ],
    targets: [
        .binaryTarget(
            name: "SquiddyCore",
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.8.0/SquiddyCore.xcframework.zip",
            checksum: "88e3ce38b32429b4166f99ead0c88a76a7a53a8955fb34875da7d24d11766354"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
