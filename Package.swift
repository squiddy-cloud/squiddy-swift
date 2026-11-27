// swift-tools-version:5.9
// The Squiddy SDK 0.4.0 for iOS: the Swift layer (module Squiddy, the one apps import) over the Kotlin framework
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
            url: "https://github.com/squiddy-cloud/squiddy-swift/releases/download/0.4.0/SquiddyCore.xcframework.zip",
            checksum: "69db3340b391564a4b92f54729f50dde87ef03f508822507198852ad20d9ce83"
        ),
        .target(name: "Squiddy", dependencies: ["SquiddyCore"]),
    ]
)
