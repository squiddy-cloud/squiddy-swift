# Changelog

Every notable change of the Squiddy SDK is recorded here. The format follows
[Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), and the versions follow
[Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) as [the compatibility policy](docs/COMPATIBILITY.md)
applies it to this SDK and to the contract `squiddy.v1`.

Each entry names the change for the app that integrates the SDK, on the platforms it concerns. A change of the public
API lands together with its dump (`squiddy/api`, `swift/api`), and its entry says what an integrator has to do.

## [Unreleased]

## [0.9.0] - 2026-12-01

### Added

- **The C library** (US 22.6.1), carried by the .NET package: the core as a shared library with a C API,
  `squiddy/api/c/squiddy.h`, for macOS (`libsquiddy.dylib`, Apple silicon and Intel), Linux (`libsquiddy.so`, x64
  and arm64, glibc) and Windows (`libsquiddy.dll`, x64), which the .NET package wraps. The options, the
  notification data and the values are JSON with the names of the conformance contract; callbacks with `user_data`,
  run one at a time on a thread of the SDK; statuses and messages instead of exceptions; an ABI version to check at
  load. The libraries export only the C API on macOS and Linux, where libcurl and OpenSSL stay private. **What to do:**
  nothing: the .NET package carries it.
- **The .NET package** `Squiddy` (US 22.6.2): the SDK for .NET 10 on Windows x64, Linux x64 and
  arm64, and macOS arm64 and x64 (WinUI, WPF, Windows Forms, console, MAUI on Windows), over the C library, which it
  carries in `runtimes/<runtime>/native/`. `SquiddyClient` has the common contract of the wrappers: `InitializeAsync`
  with `SquiddyOptions` (the durations as `TimeSpan`) and, for the platform, a storage directory and the interface's
  `SynchronizationContext` to receive the values on; the observables `Config`, `Gate` and `Strings` (a value now, a
  `Changed` event, an `IObservable<T>`); `String`, `SetLanguageAsync`, `RefreshAsync`, `HandlePushAsync`, `PushTopic`,
  `CloseAsync` and `Dispose`; `SquiddyInitializationException` and `SquiddyLanguageException` with the contract's
  errors. Only `net10.0`: .NET 8 is out of support since 2026-11-10. **What to do:** nothing; a .NET app takes the
  package from NuGet (below).
- **The .NET package on Android and iOS** (US 22.6.3): `Squiddy` also targets `net10.0-android`
  and `net10.0-ios`, and `net10.0-windows`, with the same API, for .NET MAUI apps and the other .NET apps of the two
  systems. On iOS (15 or later) it calls the C library, compiled as a static library for the devices and the
  simulators (`squiddy.xcframework`), which it links into the app; on Android (API 24 or later) it calls the SDK's
  Android library through the C API's JNI form, with the Java libraries it uses from the NuGet bindings of .NET for
  Android, which MAUI apps already have, and the others in the package. The SDK follows the app's foreground and keeps
  its files as in a native app of each system. **What to do:** nothing; the same package from NuGet (below).
- **The .NET package on NuGet** (US 22.6.5): `Squiddy` is published on nuget.org with the release, by the pipeline,
  with the same version as every other package. A .NET app adds it with `dotnet add package Squiddy`. Its guide,
  for the desktops and for .NET MAUI on Android and iOS, is https://docs.squiddy.cloud/sdk/dotnet.html, and the SDK's
  repository has a .NET MAUI sample, `samples/maui`, with the screen of the other samples and the push update through
  Firebase Cloud Messaging. **What to do:** nothing on the other platforms.
- **Every package of the SDK is at 0.9.0**: the Flutter plugin, the React Native module and the React hooks are over
  the SDK 0.9.0, with no change of their API.

## [0.8.0] - 2026-12-01

### Added

- **macOS** (12 or later, Apple silicon and Intel), for a Mac app in SwiftUI or AppKit and for Kotlin Multiplatform:
  the Kotlin targets `macosArm64` and `macosX64` (`squiddy-macosarm64`, `squiddy-macosx64` on Maven Central), a
  `macos-arm64_x86_64` slice in `SquiddyCore.xcframework`, and `.macOS(.v12)` in the Swift package, with the same API
  as on iOS. The app is in the foreground while one of its windows is visible on the screen
  (`NSApplicationDidChangeOcclusionStateNotification`): the SDK checks at once, on every return, and every
  `refreshInterval` of the configuration while visible, never while hidden, minimized, covered or with the screen
  locked. Its files are in `Library/Application Support/<bundle id>/squiddy`, the directory the JVM uses on macOS,
  kept out of Time Machine; the bundle id is the main bundle's, or `bundleId`, which a program outside an app bundle
  must give. The language is the user's first preferred language. The requests declare the desktop app
  (`app_type` `desktop`), as on the JVM. A notification of Squiddy, which reaches a running Mac app through APNs from
  Firebase Cloud Messaging, goes to `handlePush` from `application(_:didReceiveRemoteNotification:)`. **What to do:**
  nothing on the other platforms; a Mac app adds the Swift package, or a Kotlin Multiplatform project the macOS
  targets, once the release that has them is out. Kotlin 2.4 deprecates `macosX64`, which the SDK keeps as long as
  Kotlin has it. The guide is https://docs.squiddy.cloud/sdk/macos.html.
- **tvOS** (15 or later), for an Apple TV app and for Kotlin Multiplatform: the Kotlin targets `tvosArm64`,
  `tvosSimulatorArm64` and `tvosX64` (`squiddy-tvosarm64`, `squiddy-tvossimulatorarm64`, `squiddy-tvosx64` on Maven
  Central), the `tvos-arm64` and `tvos-arm64_x86_64-simulator` slices in `SquiddyCore.xcframework`, and `.tvOS(.v15)`
  in the Swift package, with the same API as on iOS. The foreground follows the same notifications of `UIApplication`
  as on iOS. Its files are in `Library/Caches/squiddy`, the one directory a tvOS app may write to, which tvOS may purge
  while the app is not running: after a purge the app starts as a new installation, with a new installation id, so an
  app that needs a stable rollout placement passes its own `entityId`. The requests declare the tvOS app (`app_type`
  `tvos`): a configuration serves it from blocks with `tvos` or `all`. A notification of Squiddy reaches it through
  APNs from Firebase Cloud Messaging, which supports tvOS, and goes to `handlePush` from
  `application(_:didReceiveRemoteNotification:fetchCompletionHandler:)`. **What to do:** nothing on the other
  platforms; an Apple TV app adds the Swift package, or a Kotlin Multiplatform project the tvOS targets, once the
  release that has them is out, and its configurations get a `tvos` block. Kotlin 2.4 deprecates `tvosX64`, which the
  SDK keeps as long as Kotlin has it. **watchOS** is not supported: Wire's runtime, which the SDK needs, publishes no
  watchOS variant. **visionOS** has no Kotlin/Native target: an Apple Vision Pro app uses the Swift package as an iPad
  app (Designed for iPad). The guide is https://docs.squiddy.cloud/sdk/tvos-visionos-watchos.html, and Squiddy's guide
  to the configuration format names `tvos` among the app types.
- **Linux and Windows, natively**, for a program without a JVM written in Kotlin Multiplatform: the Kotlin targets
  `linuxX64`, `linuxArm64` and `mingwX64` (`squiddy-linuxx64`, `squiddy-linuxarm64`, `squiddy-mingwx64` on Maven
  Central), with `Squiddy.initialize(options, storageDirectory = null)` as on the JVM. The files are where the JVM
  keeps them on the same system, so the JVM and the native build of one application share them: the chosen directory,
  or `<bundle id>/squiddy` in `$XDG_DATA_HOME` (or `~/.local/share`) on Linux and in `%LOCALAPPDATA%` on Windows; the
  bundle id is required. The language is the locale of the environment on Linux (`LC_ALL`, `LC_MESSAGES`, `LANG`) and
  the user's display language on Windows, read again at every check. A native program has no background: the SDK
  checks at once and every `refreshInterval` of the configuration. The requests declare the desktop app (`app_type`
  `desktop`). The calls go through libcurl on Linux, linked into the program with OpenSSL, which trusts the system's
  certification authorities on Debian, Ubuntu, Fedora, Red Hat and openSUSE (or the file `SSL_CERT_FILE` names), and
  through WinHttp on Windows. The Linux targets need glibc, as every Kotlin/Native program does. A Linux program needs `libz.so.1` and `libcrypt.so.1` from the system (on
  Fedora, `libxcrypt-compat`). **What to do:** nothing on the other platforms; a Kotlin Multiplatform project adds the
  targets once the release that has them is out. The guide, for every Kotlin Multiplatform target, is
  https://docs.squiddy.cloud/sdk/kotlin-multiplatform.html.
- **Kotlin/Wasm**, for a web app written in Kotlin and compiled to WebAssembly (Compose for Web): the Kotlin target
  `wasmJs` (`squiddy-wasm-js` on Maven Central), with `Squiddy.initialize(options)` as on the other platforms. It is
  the browser's SDK of Kotlin/JS, with the same code: the files in the page's `localStorage` (in memory where the
  browser refuses it), the foreground from the page's visibility, the user's language from `navigator.language`, the
  host name as the bundle id, the browser's `fetch`, and `app_type` `web`. It needs a browser that runs Kotlin/Wasm
  (WebAssembly GC: Chrome 119, Firefox 120, Safari 18.2). The npm package `@squiddy-cloud/sdk` stays Kotlin/JS and does
  not change. **What to do:** nothing on the other platforms; a Kotlin/Wasm project adds the target once the release
  that has it is out. The guide is https://docs.squiddy.cloud/sdk/kotlin-multiplatform.html.
- **Every package of the SDK is at 0.8.0**: the Flutter plugin, the React Native module and the React hooks are over
  the SDK 0.8.0, with no change of their API; the React Native module's pod still carries the iOS slices only.

## [0.7.0] - 2026-11-30

### Added

- **The npm package runs in Node.js** (22.3 or later), for a server that renders the pages of a web app or reads its
  configuration in its backend: `@squiddy-cloud/sdk` finds out where it runs at `initialize`, and in Node.js keeps its
  files in the new `storageDirectory` option (absolute or relative to the working directory, created by the first
  write, the same files as on the JVM) or, without it, in the memory of the process. A process has no background, so
  the SDK checks at once and then every `refreshInterval` of the configuration's API block; the language is the
  `language` option or `setLanguage`, or else the process's default locale; `bundleId` is required, as on the JVM. The
  requests declare the web app (`app_type` `web`). Every case of the conformance kit passes through the package in
  Node.js, in a storage directory and in memory. In a page nothing changes, `storageDirectory` is not read, and a page
  simulated in Node.js (jsdom) stays a page. Kotlin code compiled to JavaScript gets
  `Squiddy.initialize(options, storageDirectory)`. Up to 0.6.0, `initialize` threw in Node.js
  (`addEventListener is not a function`). **What to do:** nothing in a page; a Node.js server initializes the package
  as a page does, with `bundleId` and, to keep the configuration across restarts, `storageDirectory`.
- **Server rendering** (Next.js, Remix, any server that renders the pages of a web app): `serialize(squiddy)` gives the
  configuration a server's instance holds as an opaque string for the page it renders (the configuration with its
  fingerprints and the language it was asked in; no key, no installation id; `null` before the first configuration),
  `restore(state)` reads from it, without an instance, the values a page starts from (`ready` from the cache, the gate,
  the strings), the same on the server and in the browser, and the new option `initialState` starts the page's
  instance from it: `ready` at once, from the call itself, with the configuration kept in its storage, and a first
  check that sends the state's fingerprints, which an unchanged configuration answers with `not_modified`. A string
  that `serialize` did not make is refused with an `Error`. The hooks of `@squiddy-cloud/react` take the snapshot in
  the new `initial` prop of `SquiddyProvider`, so the server's markup is configured and the browser hydrates it. The
  Next.js sample (`samples/nextjs`, App Router) shows it. **What to do:** nothing, unless the app renders on a server;
  the Edge runtime of Next.js is not supported, its Node.js runtime is.

## [0.6.0] - 2026-11-29

### Added

- **The React Native module**, `@squiddy-cloud/react-native` on npm, for Android and iOS, over the AAR and the Swift
  package of this same release, whose logic it does not copy. Its TypeScript API is the npm package's (`initialize`,
  `config`, `gate`, `strings`, `onConfig`, `onGate`, `onStrings`, `string`, `setLanguage`, `refresh`, `settled`,
  `close`), plus `handlePush` and `pushTopic` for the push update; its calls are synchronous, as on the web. It is a
  TurboModule, so it needs React Native's new architecture (0.88 or later). On iOS it installs with CocoaPods (`pod
  install`, React Native's default and Expo's), from the podspec its npm package carries with the SDK's Swift layer and
  XCFramework (nothing from the CocoaPods trunk), or with Swift Package Manager (`npx react-native spm`), over the Swift
  package. On Android the app compiles against API 37 with Kotlin 2.4 (2.4.20 with Expo SDK 58). Every case of the
  conformance kit passes through it on an emulator and on a simulator, with CocoaPods and with Swift Package Manager,
  and in an Expo app on Android and iOS. The React Native sample (`samples/react-native`) shows it with the hooks and
  the push update through `@react-native-firebase/messaging`, and the guide is
  https://docs.squiddy.cloud/sdk/react-native.html. **What to do:** nothing, unless the app is a React Native app.
- **The React hooks**, `@squiddy-cloud/react` on npm, the same on the web and in React Native: `SquiddyProvider` holds
  the instance the app created with the npm package or with the React Native module, and `useSquiddyState`,
  `useSquiddyConfig`, `useSquiddyGate`, `useSquiddyString` and `useSquiddy` follow its values. On the server, and while
  React hydrates, they return the initial state (`pending`), so server rendering does not break. The package is the
  JavaScript compiled from their TypeScript, with its declarations, and a client module (`'use client'`) for React
  Server Components, so Next.js and Node.js take it as it is. React 18 or later is a peer dependency; the guide is
  https://docs.squiddy.cloud/sdk/web.html. **What to do:** nothing; a React app may use them instead of its own
  listeners.
- **Every package of the SDK is at 0.6.0**, the two new npm packages included, which a release stages for approval
  with the SDK's own npm package.

## [0.5.0] - 2026-11-29

### Added

- **`LocalizedStrings.toMap()`**: every string of a set of strings, by key, as `string(key)` reads it (the language of
  the request first, then the default one, an empty string included). It is for a bridge that cannot call `string`
  when the app reads a string, such as the platform channel of the Flutter plugin; an app keeps reading its strings
  with `string`. Kotlin, Java and Swift (`toMap()`); the dumps `squiddy/api` and `swift/api` have it. **What to do:**
  nothing.
- **`strings.keys()` in JavaScript** (`LocalizedStrings` of the npm package): the key of every string of a set of
  strings, in either language, an empty one included, each once; `string(key)` reads each of them. It is for a bridge
  that hands its app every string at once, such as the Flutter plugin on the web; a page keeps reading its strings with
  `string`. The dump `squiddy/api/js/squiddy.d.mts` has it. **What to do:** nothing.
- **The Flutter plugin**, [`squiddy_flutter`](https://pub.dev/packages/squiddy_flutter) on pub.dev, for Android, iOS
  and the web, over the AAR, the Swift package and, on the web, the npm package of this same release, whose logic it
  does not copy: `flutter pub add squiddy_flutter`. Every case of the conformance kit passes through it on an emulator,
  a simulator and in Chrome (but push, which the web does not have: there `handlePush` returns `false` and `pushTopic`
  throws). On iOS it needs Swift Package Manager, which Flutter uses by default (CocoaPods is not supported); on the
  web the app's `web/index.html` maps `@squiddy-cloud/sdk`, at the plugin's version, in an import map. The Flutter
  sample (`samples/flutter`) shows it with the push update through `firebase_messaging`, and the guide is
  https://docs.squiddy.cloud/sdk/flutter.html. Every package of the SDK, the plugin included, is at 0.5.0.
  **What to do:** nothing, unless the app is a Flutter app.

## [0.4.0] - 2026-11-27

### Changed

- **Breaking: an empty string is a text, and `string(key)` returns it.** A change of behaviour from 0.1.0 to 0.3.0,
  where the SDK skipped a translation that was `""` and fell back to the configuration's default language, then to the
  app's `fallback` (or `null`), so that `string(key)` never returned an empty text. Now `""` is returned as it is,
  with or without `fallback`, and only a key that the language does not have falls back, as before. Squiddy's
  dashboard writes a cell of its translations grid left blank as `""` in that language, and Squiddy sends it as it is,
  so a key left blank in a language stays blank in the app, as whoever manages the configuration chose. It holds for
  every lookup, on every platform: `Squiddy.string`, with and without `fallback`, `Squiddy.strings`,
  `RemoteConfiguration.strings` and `LocalizedStrings.string`, from Kotlin and Java, in Swift (`string(key:)` and
  `string(key:fallback:)`) and in JavaScript (`string(key, fallback?)` and `strings`). No signature changes, and the
  dumps (`squiddy/api`, `swift/api`) stay as they are. **What to do:** where the app should show a text, fill the cell
  of that language in the dashboard; an app that wants a text of its own for an empty one checks for `""` itself.
- **The texts of the gate may be empty, and arrive as Squiddy sends them.** Squiddy now sends a notice (`appUpdate`,
  `inFoPoint`) whose row in the app's language is left blank with an empty title and message, and answers
  `IncompleteConfiguration` (5001) only for a notice with no row in that language nor a `default` row. The SDK passes
  the texts on as it always did, empty ones included, and `AppGate.UpdateRequired` and `AppGate.Maintenance` still
  follow the notice's flag, not its texts: an app that shows the gate's message receives `""`, and shows a text of its
  own or none. The documentation of `AppGate`, `AppUpdateNotice` and `InfoPointNotice` no longer says that Squiddy
  always sends a message.

## [0.3.0] - 2026-11-23

### Changed

- **Breaking: the configuration decides the periodic check, and by default there is none.** While the app stays in the
  foreground, the SDK now checks at intervals only when the API block Squiddy serves to the app has a `refreshInterval`
  (from 30 to 86,400 seconds; `0` turns it off), which Squiddy sends as `server_api.refresh_interval_seconds`, a field
  added to the contract `squiddy.v1`. Without the field, the case of every configuration written before it and of a
  Squiddy that predates it, there is no periodic check, where 0.2.0 checked every 5 minutes. The checks at
  start-up, on a return to the foreground, on a push update (`handlePush`) and on `refresh()` stay as they were, on
  every platform. The frequency is kept with the stored configuration, so it holds after a restart and after a
  `not_modified` answer; a configuration received with another frequency reschedules the next check. The SDK reads a
  value under 30 seconds as 30 and a negative one as 0, which Squiddy never sends. **What to do:** an app that relied
  on the periodic check, and receives no push updates, asks whoever manages its configuration for a `refreshInterval`
  in its API block (for example `300`, 5 minutes, on the `web` block); otherwise it sees a new configuration at its
  next start or return to the foreground. Every installation in the foreground calls once per interval with the
  key, against the calls a minute of the key's plan: the README («The periodic check») has the count. On the JVM,
  which has no foreground to return to, an app without the field checks only at start-up, on `refresh()`, on
  `handlePush` and on a change of language.

### Removed

- **Breaking: `refreshInterval` is no longer an option**, since the configuration decides the periodic check (see
  `Changed`). Gone from the API, with their dumps (`squiddy/api`, `swift/api`):
  - Kotlin: the `refreshInterval` parameter and property of `SquiddyOptions`, and the constants
    `SquiddyOptions.DEFAULT_REFRESH_INTERVAL` and `SquiddyOptions.MINIMUM_REFRESH_INTERVAL`;
  - Java: `SquiddyOptionsBuilder.refreshInterval(java.time.Duration)`;
  - Swift: `SquiddyOptions.refreshInterval`, the `refreshInterval:` argument of its initializer, and
    `SquiddyOptions.defaultRefreshInterval` and `SquiddyOptions.minimumRefreshInterval`; in the framework `SquiddyCore`,
    the argument `refreshIntervalSeconds:` of the refined initializer and the properties `defaultRefreshInterval` and
    `minimumRefreshInterval`, which only the Swift layer uses;
  - JavaScript and TypeScript: the member `refreshIntervalMillis` of the options of `initialize`. TypeScript refuses
    it; a page in JavaScript that still passes it is not refused, and the member is ignored.

  **What to do:** delete the option where the app sets it; the code does not compile with it (Kotlin, Java, Swift,
  TypeScript). Nothing else of the API changes.

### Fixed

- **No file operation starts after `close()`.** An instance closed while its I/O thread was reading the stored
  configuration still saved the installation id afterwards, and one closed as Squiddy's answer arrived still wrote that
  answer to the device: after `close()` had returned, even in a directory the app had removed meanwhile, which the write
  created again. Now nothing starts on the disk once `close()` has returned, on every platform. `close()` still returns
  at once, so a read or a write that was already running ends just after it.

## [0.2.0] - 2026-11-20

### Added

- **On npm, for the browser.** Web apps add `npm install @squiddy-cloud/sdk` and
  `import { initialize } from "@squiddy-cloud/sdk"`: the SDK compiled with Kotlin/JS to a library of ES modules, with
  TypeScript declarations, for a bundler (Vite, webpack, esbuild) or a `<script type="module">`. Its one dependency is
  `ws` from 8.21.3, a dependency of Ktor that the browser never loads but that a bundler resolves. Node.js is not a
  supported runtime.
- **The browser target.** A `js` target and a facade for JavaScript and TypeScript, `cloud.squiddy.sdk.web`:
  `initialize(options)` takes a plain object and returns a `Squiddy` with `config`, `gate` and `strings` (the same
  object while they do not change), `string(key, fallback?)`, the listeners `onConfig`, `onGate` and `onStrings` (each
  returns the function that stops it), `settled()` (a `Promise` of the first state that is not `pending`),
  `setLanguage`, `refresh` and `close`. The states, gates and errors have a `kind` string, a closed set like their
  Kotlin classes. In a page the SDK calls Squiddy with `fetch`, through the data plane's CORS, names itself in
  `X-User-Agent`, sends `app_type` `web`, keeps its archive and installation id in `localStorage` (in memory where the
  browser refuses it), checks while the page is visible (`document.visibilityState`) and follows
  `navigator.language`. Its TypeScript declarations are dumped in `squiddy/api/js/squiddy.d.mts`. There is no push
  update in a page: a page cannot subscribe to a topic of Firebase Cloud Messaging, and it checks whenever it becomes
  visible.
- **Kotlin/JS on Maven Central.** `cloud.squiddy:squiddy-js`, the klib of the `js` target: a Kotlin Multiplatform
  project with a `js` target takes it through `cloud.squiddy:squiddy:0.2.0`, and calls
  `Squiddy.initialize(SquiddyOptions(...))`, as on the other platforms.

### Changed

- **The POM** names the SDK's guide, `https://docs.squiddy.cloud/sdk/`, as the project's page, and the developer
  Squiddy with `contact@squiddy.cloud` and `https://squiddy.cloud`. The API of Android, the JVM and iOS does not change.

## [0.1.0] - 2026-11-19

The first version of the SDK: everything below is new.

### Added

- **On Maven Central.** Android and JVM projects add `implementation("cloud.squiddy:squiddy:0.1.0")`, and Gradle picks
  the artifact of the platform (`squiddy-android`, `squiddy-jvm`, and the iOS klibs for a Kotlin Multiplatform app).
  Every artifact comes with its sources and its API reference, and is signed.
- **As a Swift package.** iOS apps add `https://github.com/squiddy-cloud/squiddy-swift` at `0.1.0` with Swift Package
  Manager, and import `Squiddy`: the Swift layer and, as a binary target, the release's `SquiddyCore.xcframework`,
  checked against its checksum.
- **One SDK for Android, the JVM and iOS.** A Kotlin Multiplatform library under the Apache License 2.0, for Android
  API 24 and later (compiled against API 37, which OkHttp 5.5 requires of the apps too), Java 17 and later, and iOS 15
  and later on devices and on the simulators of Apple silicon and Intel Macs.
- **The data-plane contract of Squiddy.** The SDK calls `squiddy.v1.ConfigService/GetRemoteConfiguration` with the
  Connect protocol in binary, over Ktor (OkHttp on Android and the JVM, `NSURLSession` on iOS). Its copy of
  `config.proto` is Squiddy's file byte for byte, and the protocol's messages stay inside the SDK.
- **The API key travels only in `X-API-Key`.** It never appears in a log line, a URL or a `toString`. Every call names
  the SDK in its `User-Agent` (`squiddy-kotlin/<version>`), times out after 10 seconds by default and follows no
  redirect.
- **Initialization from the app's context.** `Squiddy.initialize` takes `SquiddyOptions` (`host`, `apiKey`, `appId`,
  `appVersion` as `YYYY.MM.DD`, `appMode`, and optionally `customParams`, `bundleId`, `language`, `entityId`,
  `timeout`, `refreshInterval`, `pushRefreshJitter`, `logger`). It validates them and reads the rest from the
  platform: the app type (`android`, `ios`, `desktop`), the bundle id and the language. It reads and writes no file
  on the calling thread (see below).
- **The configuration as observable state.** `Squiddy.config` is a `StateFlow<SquiddyState>`: `Pending`, then
  `Ready` with its `ConfigurationOrigin` (`CACHE` or `NETWORK`), or `Failed` with the error and the last valid
  configuration. `RemoteConfiguration` gives the version, the `ServerApi` block and its settings, whose
  `asInt()`, `asDouble()` and `asBoolean()` throw a `SettingTypeException` for a value of another type. `refresh()`
  asks for an update, and `close()` ends the instance.
- **Typed errors.** `SquiddyError` has one case per failure of the data plane: `Unauthenticated`, `AppNotPublished`,
  `InvalidRequest`, `IncompleteConfiguration`, `TenantSuspended`, `ServerError` (with Squiddy's `exceptionCode`),
  `RateLimited` (with `retryAfter`), `Network`, `Timeout` and `MalformedResponse`.
- **Offline first.** The last valid configuration is stored on the device and served before the network, also across
  launches. It is written atomically, and the API key is never stored. It lives in `noBackupFilesDir` on Android, in
  `Application Support` on iOS (kept out of backups), and in the app's directory of the system's data directory on
  the JVM: on macOS in `Application Support`, kept out of Time Machine with `tmutil addexclusion`, and on Windows in
  `%LOCALAPPDATA%`, which a roaming profile does not carry.
- **Gradual rollouts.** Each installation gets an id of its own, a UUID sent as `entity_id`, so that a percentage
  rollout reaches a stable share of the installations. A backup restored onto another device, a Mac set up from a
  Time Machine backup or a roaming Windows profile does not carry it. An app can pass its own id instead
  (`entityId`).
- **Conditional requests.** A call carries the fingerprints of the stored configuration and languages, so Squiddy
  answers `not_modified` or leaves out what did not change; the SDK merges the partial answer into the stored one.
  From a Squiddy that echoes `lang_fingerprint` with unchanged languages (release `20261118-39b4121` and later), an
  answer without languages and without the echo removes the stored languages: the configuration no longer has any for
  the app. The archive remembers whether its server has echoed, so the answers of an earlier server keep the
  languages as before.
- **The refresh policy.** The SDK checks the configuration at every start, whenever the app comes back to the
  foreground, and every `refreshInterval` while it stays there (5 minutes by default, at least 30 seconds); never in
  the background. A check is a conditional call: an unchanged configuration costs a `not_modified` answer. The
  foreground comes from the activities on Android, from `UIApplication`'s notifications on iOS, and is permanent on the
  JVM. After a failure it keeps serving the stored configuration and retries with an exponential backoff with jitter.
  It honours `Retry-After` after a 429, and after `Unauthenticated` it stops until `refresh()`. The README counts the
  installations in the foreground that a key of each plan holds.
- **Mandatory updates and maintenance.** `Squiddy.gate` is a `StateFlow<AppGate>`: `None`, `UpdateRequired` or
  `Maintenance`, with the title and message Squiddy sends in the app's language, also from the stored configuration.
  The notices are readable as `RemoteConfiguration.appUpdate` and `infoPoint`.
- **Localized strings.** `Squiddy.string(key)` and `string(key, fallback)` read the configuration's strings in the
  app's language, then in the default language, then the fallback; `Squiddy.strings` observes them. An empty string is
  a missing translation, as a cell left blank in the dashboard's translations grid: the lookup falls back and never
  returns an empty text. The titles of `AppGate` keep their meaning: empty when the configuration gives none.
- **The language follows the user and the app.** `Squiddy.setLanguage(language)` (in Swift `try setLanguage(_:)`,
  which throws `SquiddyLanguageError`) chooses the language of the requests, and `null` follows the user's again. The
  user's language is followed while the app runs: through the app's configuration changes on Android,
  `NSCurrentLocaleDidChangeNotification` on iOS, and at every check on the JVM. After a change the strings are read in
  the new language at once, and the SDK checks with Squiddy at once, in the foreground, so the texts of `gate` follow;
  the archive keeps the language each configuration was received in, and no call is made for a language it already has.
- **Push update.** Squiddy can ask an app's installations to update now, with a data-only message of Firebase Cloud
  Messaging sent to the configuration's topic. The app subscribes to `Squiddy.pushTopic` and passes the data of the
  messages it receives to `Squiddy.handlePush(data)` (in Swift `handlePush(_ userInfo:)`, in Java
  `getPushTopic()` and `handlePush(Map)`), which returns `true` for Squiddy's (`squiddy` = `refresh`) and checks the
  configuration after a random wait of up to `pushRefreshJitter` (60 seconds by default, zero allowed; in Java
  `SquiddyOptionsBuilder.pushRefreshJitter(Duration)`), in the background too. The wait respects `Retry-After`, the
  backoff and the stop after `Unauthenticated`, and a burst of notifications costs one call. The topic follows a rule
  Squiddy computes in the same way, from the key's SHA-256 and the app id (the README has it, with its test vectors),
  so each environment has its own topic. The SDK does not depend on Firebase; the README shows the wiring on Android
  and iOS.
- **Logging.** A `SquiddyLogger` receives the SDK's `DEBUG` and `WARNING` lines, never the API key.
- **No disk access on the calling thread.** `initialize` reads and writes no file on the thread that calls it, on every
  platform: the SDK finds and readies its directory and reads and writes its files on its own I/O threads, and
  `config` is `Pending` until the stored configuration is read. On Android it runs under a StrictMode thread policy
  that detects disk reads and writes without a violation, also when it asks for `noBackupFilesDir`. No member of an
  instance waits for the disk.
- **Android artifact.** An AAR that asks only for `INTERNET`, publishes R8 consumer rules and declares no component or
  initializer of its own (OkHttp's `androidx.startup` initializer stays, and the README says how to remove it).
- **JVM artifact.** A JAR of Java 17 class files.
- **A Java facade, on the JVM and on Android.** Java builds the options with `SquiddyOptionsBuilder`, every option
  included, the timeout and the refresh interval as `java.time.Duration` (on Android below API 26 with core library
  desugaring, as any use of `java.time`), and creates an instance with a static call: `SquiddyJvm.initialize(options)`
  or `SquiddyJvm.initialize(options, storageDirectory)`, and `SquiddyAndroid.initialize(context, options)`. It follows
  `config`, `gate` and `strings` with `addConfigListener`, `addGateListener` and `addStringsListener`, which call a
  `SquiddyListener` on a background thread of the SDK and return a `SquiddyObservation` to `cancel()`, and reads the
  `retryAfter` of a `RateLimited` with `SquiddyErrors.retryAfter(error)`. `refresh()`, `setLanguage(...)` and `close()`
  are plain Java. The listeners serve Kotlin without coroutines as well.
- **iOS artifact.** `SquiddyCore.xcframework`, a dynamic framework with a device slice and a simulator slice for both
  kinds of Mac, under the Swift module `Squiddy`.
- **The Swift API.** `import Squiddy`: `try Squiddy.initialize(_:)` with a `SquiddyOptions` struct whose durations are
  seconds; `config`, `gate` and `strings` with `value`, `observe(_:)` (on the main thread, cancellable, a Combine
  `Cancellable`) and `values` (an `AsyncStream`); `SquiddyError` and `SettingTypeException` as Swift `Error`s, and
  the Swift enums `SquiddyInitializationError` and `SquiddyLanguageError`; `setLanguage(_:)`, `pushTopic` and
  `handlePush(_:)`. No member of the SDK's types takes or returns a Kotlin type.
- **Versions and a guarded API.** The version comes from the release tag `vX.Y.Z`, and every other build is a
  `-SNAPSHOT`. The public API is dumped for the JVM, Android and iOS (Kotlin) and for SquiddyCore's Objective-C header
  (Swift), and the CI fails when the API changes without its dump. [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) says
  what each version promises.
- **Closed sets.** `AppGate`, `SquiddyState`, `SquiddyError` with its subclasses, the enums `ConfigurationOrigin` and
  `SquiddyLogLevel`, and in Swift the enums `ConfigurationOrigin`, `SquiddyLogLevel`, `SquiddyInitializationError` and
  `SquiddyLanguageError` can be matched with an exhaustive `when` or `switch`, without an `else` or `default`. From
  1.0.0 a new member of one of them comes only in a MAJOR version. Before 1.0.0 a MINOR may change them, with an entry
  here that names the member, and a PATCH never does. Golden tests, in Kotlin and in Swift, list the members and fail
  on any change of them, so none goes out unannounced.

[0.9.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.9.0
[0.8.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.8.0
[0.7.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.7.0
[0.6.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.6.0
[0.5.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.5.0
[0.4.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.4.0
[0.3.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.3.0
[0.2.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.2.0
[0.1.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.1.0
