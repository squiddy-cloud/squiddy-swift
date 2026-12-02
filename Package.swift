// swift-tools-version:5.9
// The Squiddy SDK 0.9.0 for iOS, macOS and tvOS: the Swift layer (module Squiddy, the one apps import) over the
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
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.9.0/SquiddyCore.xcframework.zip",
            checksum: "962b079ba64e83cda8def23ff680644244e3fa354f157beccf993df08a02ba9f"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
