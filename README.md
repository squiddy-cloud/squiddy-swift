# Squiddy SDK for iOS, macOS and tvOS

The Swift package of the [Squiddy](https://squiddy.cloud) SDK, version 0.12.0. An iOS, macOS or tvOS app reads
its remote configuration from Squiddy (settings, the update-required and maintenance gate, localized strings), keeps
the last valid one for offline starts, and follows its changes. iOS 15 or later, macOS 12 or later, tvOS 15 or later,
Swift 5.9 or later. On Apple Vision Pro an app uses the package as an iPad app (Designed for iPad); there is no
watchOS build.

## Installation

In Xcode: **File › Add Package Dependencies…**, enter `https://github.com/squiddy-cloud/squiddy-swift`, and add the library
`Squiddy` to the app's target. In a `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/squiddy-cloud/squiddy-swift", from: "0.12.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [.product(name: "Squiddy", package: "squiddy-swift")]),
]
```

## Usage

```swift
import Squiddy

let squiddy = try Squiddy.initialize(SquiddyOptions(
    host: "https://squiddy.example.com", apiKey: "sqd_…", appId: "my-app",
    appVersion: "2026.11.17", appMode: "release"))

let observation = squiddy.gate.observe { gate in
    switch gate {
    case let blocked as AppGate.Blocked: showBlock(blocked.title, blocked.message)
    case let maintenance as AppGate.Maintenance: showMaintenance(maintenance.title, maintenance.message)
    case let update as AppGate.UpdateRequired: showUpdate(update.title, update.message)
    default: showApp()
    }
}

let title = squiddy.string(key: "welcome_title", fallback: "Welcome")
```

`config`, `gate` and `strings` give the value now, a callback on the main thread (`observe`) or an `AsyncStream`
(`values`). Every type and member carries its documentation, which Xcode shows.

## Diagnostics of the SDK

The SDK also sends Squiddy its own diagnostics: its errors and warnings and, from one instance in ten, how long its
work takes. **It is on by default**, with or without a `logger`. They go to the logs of your Squiddy server.

- **What is sent:** for each event its code, severity, time and attributes and, for some codes, the type of the
  exception and its stack, which may name your classes and methods. With them `app_id`, `app_version`, `sdk_version`,
  `platform`, `os_version` (never with `collectDeviceInfo: false`) and the installation id. Never the text of a log
  line, the message of an exception, `external_id`, the custom attributes or the push token. Errors are also saved on
  the device until they are sent.
- **Turning it off:** in Squiddy's dashboard, page **SDK**, section **SDK diagnostics**, switch **Send diagnostics to
  Squiddy**, for the whole organization. The package has no option for it, and `collectDeviceInfo` does not turn it off.
- **What to declare:** the package has no privacy manifest. Declare in your app's `PrivacyInfo.xcprivacy` and in its
  privacy label on the App Store `NSPrivacyCollectedDataTypeCrashData`, `NSPrivacyCollectedDataTypePerformanceData` and
  `NSPrivacyCollectedDataTypeOtherDiagnosticData`, each linked to the user, not used for tracking, with the purpose
  `NSPrivacyCollectedDataTypePurposeAppFunctionality`. Declare in the same way `NSPrivacyCollectedDataTypeDeviceID`, for
  the installation id, which every check sends, with the diagnostics on or off. The data of the device that the checks
  carry (`collectDeviceInfo`) are declared besides: `NSPrivacyCollectedDataTypeOtherDiagnosticData` again and, for the
  last known position, `NSPrivacyCollectedDataTypePreciseLocation`.

## What the package holds

- `Sources/Squiddy`: the Swift layer, plain Swift with no dependency beyond Foundation and Combine.
- `SquiddyCore.xcframework`: the SDK's Kotlin code, compiled as a dynamic framework with, for iOS and for tvOS, a
  slice for devices (`arm64`) and one for the simulators of Apple silicon and Intel Macs, and a slice for macOS
  (`arm64` and `x86_64`), with its debug symbols. It is the asset of
  this version's [release](https://github.com/squiddy-cloud/squiddy-swift/releases/tag/0.12.0), and `Package.swift` names it
  by URL and by checksum.

The same SDK, at the same version, is on Maven Central for Android and the JVM: `cloud.squiddy:squiddy:0.12.0`.
[CHANGELOG.md](CHANGELOG.md) lists the changes of every version.

The release pipeline of the SDK writes this repository at every release, from the SDK's own repository: a change made
here is replaced by the next release.

## License

[Apache License 2.0](LICENSE).
