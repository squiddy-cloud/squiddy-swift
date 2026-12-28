# Changelog

Every notable change of the Squiddy SDK is recorded here. The format follows
[Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), and the versions follow
[Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) as [the compatibility policy](docs/COMPATIBILITY.md)
applies it to this SDK and to the contract `squiddy.v1`.

Each entry names the change for the app that integrates the SDK, on the platforms it concerns. A change of the public
API lands together with its dump (`squiddy/api`, `swift/api`), and its entry says what an integrator has to do.

## [Unreleased]

## [0.12.0] - 2026-12-28

### Added

- **The SDK sends Squiddy its own diagnostics** (US 29.5.1 to 29.5.5): its errors and warnings and, from one instance
  in ten, how long its work takes, with a call of their own, `ReportDiagnostics`. It is **on by default**: an app that
  updates the SDK sends them with no code of its own, with or without a `logger`, once an answer of Squiddy says they
  are on, and they go to the logs of your Squiddy server. An event carries its code, severity, time and attributes and,
  for some codes, the type of the exception and its stack, which may name classes and methods of your app; never the
  text of a line, the message of an exception, `external_id`, the custom attributes or the push token. The errors are
  also saved on the device until they are sent, so `close()` now promises no file operation of the SDK once it has
  returned except saving an error that happens afterwards. The contract copy (`proto/squiddy/v1/diagnostics.proto`)
  and the catalogue of the codes (`docs/diagnostics-events.json`) come with it. See the README, «Diagnostics», for
  everything that is sent. **What to do:** declare the data in the store listings of the app. On the App Store: Crash
  Data, Performance Data, Other Diagnostic Data and, for the id of the installation, Device ID (see «Changed»), linked
  to the user, not used for tracking, for App Functionality (the Flutter plugin and the React Native module declare them
  in their privacy manifests; the Swift package, the .NET package, a Kotlin Multiplatform app and a C program need them
  in the app's own). On Google Play: Crash logs, Diagnostics and, under Device or other IDs, the id of the installation.
  `collectDeviceInfo = false` does not turn the diagnostics off: an app that set it to declare nothing declares them
  now, or turns off **Send diagnostics to Squiddy** in Squiddy's dashboard (page **SDK**, section **SDK diagnostics**)
  and keeps it off.

### Changed

- **Every line of the SDK's log starts with its code** (US 29.5.1), in brackets: `[<code>]`, such as
  `[sdk.check.failed]`. The codes are listed in `docs/diagnostics-events.json`. A check that fails now has a line of
  its own, `sdk.check.failed` at `WARNING`, each time, also without a network. **What to do:** to recognize a line,
  match its code and not the start of its text.
- **A listener that throws no longer reaches the app's uncaught exception handler** (US 29.5.5): one added with
  `addConfigListener`, `addGateListener` or `addStringsListener`. Its observation ends, as the documentation already
  said, and the SDK reports `sdk.fatal` to its logger and, while the diagnostics are on, to Squiddy. So an app on
  Android no longer crashes on it, and the app's crash reporting no longer sees it. **What to do:** catch the
  exceptions inside the listener and report them to your own tool.
- **The privacy manifests declare the id of the installation**: those of the Flutter plugin and of the React Native
  module now have the entry `NSPrivacyCollectedDataTypeDeviceID`, linked to the user, for the app's functionality and
  not for tracking. What a check sends does not change: each one already sent that random id. **What to do:** add
  **Device ID** to the privacy label of the app on the App Store, with the diagnostics on or off; an app that uses the
  Swift package, the .NET package, Kotlin Multiplatform or the C library adds the entry to its own manifest too.

## [0.11.0] - 2026-12-13

### Added

- **`SquiddyCallbacks.onServerUnreachable(error, consecutiveFailures)`** (US 26.6.1), a fourth callback with a default:
  the SDK calls it once for each check that fails with `SquiddyError.Network`, `SquiddyError.Timeout` or
  `SquiddyError.ServerError`, the automatic retries of the backoff included, so an app can react when Squiddy does not
  answer or is broken without watching `config`. A failure of any other kind (`Unauthenticated`, `AppNotPublished`,
  `InvalidRequest`, `IncompleteConfiguration`, `TenantSuspended`, `RateLimited`, `MalformedResponse`) calls nothing.
  `consecutiveFailures` counts the attempts that failed in a row since the last success (or the start), of any error,
  the one that ends now included: 1 for the first failure after a success. It is delivered in order with the two
  notifications, on the thread of the notifications, and may run before `config` is `Failed`; a call that throws is
  logged. `close()` stops the call for a check under way. An app that does not override it behaves as in 0.10.0. The
  Swift layer has the closure `onServerUnreachable: (SquiddyError, Int) -> Void`; the C library, ABI 1.4, has
  `squiddy_init_with_failure_callback` and the function type
  `squiddy_server_unreachable(error_json, consecutive_failures, user_data)`, and a program built with ABI 1.3 runs on
  it as before; the npm package, Flutter, React Native, React and .NET have the function in their
  own form, with the error type each already uses for a failed `config`. The API dumps (`squiddy/api`,
  `swift/api`), the JNI form of the C API and `conformance/contract.json`, with a new case, `server-unreachable`, change
  with it. **What to do:** nothing; an app that wants to hear of the failures implements the callback.
- **`device_info` in every check, and the option `SquiddyOptions.collectDeviceInfo`** (US 26.6.7): the SDK now sends the
  data of the device as field 21 of the request, a flat JSON object that Squiddy keeps in the device's row of the
  registry, apart from `custom_attributes`. It is **on by default**: an app that updates the SDK sends it with no code
  of its own, so **its privacy label on the App Store and its «Data safety» form on Google Play must say so**. This
  entry gives the object the one field `osName` (`Android`, `iOS`, `tvOS`, `macOS`, `Linux`, `Windows`; on the JVM the
  system it runs on, left out for one that is not macOS, Windows or Linux); an iPad is `iPadOS` from the Apple readers
  below, and the web (a page, Node.js) gives no field in this entry, so it sends none until the desktop and web entry. The readers of each platform add their fields
  in the entries that follow, Android's first. `collectDeviceInfo = false` sends none and reads none; the Java
  builder has `collectDeviceInfo(boolean)`, the Swift layer `SquiddyOptions.collectDeviceInfo`, the C library the key
  `collectDeviceInfo` of the options JSON (ABI 1.4: a boolean or null, anything else is refused, as for the other
  options), and the npm package, Flutter, React Native and .NET the option in their own form (`CollectDeviceInfo` in
  .NET). The data are read together with `beforeCheck`, at each check, for one second at most: a field not read in time,
  or one whose reading throws, is left out (never `null`) and the check goes on with the others, with a log line that
  names the field and never a value; a check with no field sends no `device_info` (never `{}`); a text over 512
  characters is cut to its first 512. The values are never written to the log or to `SquiddyOptions.toString()`. The
  contract copy (`proto/`, from Squiddy `dev`), the API dumps, `conformance/contract.json` and its two new cases,
  `device-info-by-default` and `device-info-off`, and the request log of the fake Squiddy (`deviceInfoNames`) change
  with it. **What to do:** to keep sending nothing, set `collectDeviceInfo` to `false`; otherwise update the privacy
  declarations of the app.

- **The data of an Android device** (US 26.6.8): on Android the `device_info` of every check now has the fields of the
  groups A to H of the Catalogo that Android gives, read from the application context on the SDK's I/O threads: the
  system and its version, the model and what kind of device it is (`phone`, `tablet`, `tv`, `watch`), the screen, the
  language and region, the app's build and installer, the settings of accessibility, the connection, the battery, the
  free disk and memory and the heat (the list is in the README, "The data of the device"). A field Android does not
  give, or gives blank, is left out; `measurementSystem` (API 28), `thermalState` (API 29) and `isBoldTextOn` (API 31)
  are read only from their level. **New permission: the SDK's manifest now declares `ACCESS_NETWORK_STATE`**, besides
  `INTERNET`, and it reaches the manifest of every app that integrates the SDK, Flutter, React Native and .NET apps on
  Android included (a normal permission, granted at install). It tells `networkType`, `isMetered` and `isVpn`. An app
  that does not want it adds `<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"
  tools:node="remove" />` to its own manifest: the SDK then leaves the six fields of the network group (`networkType`,
  `carrierName`, `carrierCountry`, `isRoaming`, `isVpn`, `isMetered`) out and goes on with the others, with no
  call to Android about the network. `:r8-check` now expects the two permissions. **What to do:** to send nothing of the
  device set `collectDeviceInfo` to `false`; to keep the data, update the privacy declarations of the app (the «Data
  safety» form of Google Play), which must now list what the SDK reads: the model and the system, the screen, the
  language, the installer of the app, the kind of connection, the battery level and the free space; to drop the network
  fields, remove `ACCESS_NETWORK_STATE` as above.

- **The data of an Apple device** (US 26.6.9): on iOS, iPadOS, tvOS and macOS the `device_info` of every check now has
  the fields of the groups A to H of the Catalogo that each of them gives (the list is in the README, "The data of the
  device"): the system, the model, the screen, the language and region, the app's build and install source, the
  settings of accessibility, the connection, the battery, the free memory and the heat, and on a Mac the disk. An iPad
  is now `iPadOS` and `tablet`. A field the system does not give, or gives blank, is left out; the screen, the
  appearance, the text size and the battery are read on the main thread, after the other fields, and are left out of
  a check whose reading the busy main thread holds up for the whole second. `screenPpi` comes from a table of the
  iPhone, iPad and iPod models of the SDK's, and `screenDiagonalInches` from it; a model the table lacks leaves both
  out. `installSource` is `development` in a simulator and for a build with a provisioning profile, `appStore` or
  `testFlight` by the receipt otherwise, and left out for a build that has none of them (a Mac app with a Developer
  ID). `networkType` and `isMetered` come from `NWPathMonitor`, which lives only for the reading. iOS, iPadOS and tvOS
  never call the disk-space APIs: they have no `storageTotalMb` or `storageFreeMb`, and a manifest needs no entry for
  them; a Mac reads the volume of the home. **Nothing new is asked of the user or of the app**: no permission, no
  entitlement and no usage description. **The frameworks link new system frameworks** (`Network.framework` on all
  three platforms, UIKit on tvOS, AppKit, CoreGraphics and IOKit on macOS), which the XCFramework, the Kotlin
  targets and the macOS C library (`libsquiddy.dylib`) record themselves; the binaries grow by about 235 KiB (iOS),
  385 KiB (tvOS) and 423 KiB (macOS) a slice. An app that links the C library's static library for iOS itself adds
  `Network` to its frameworks (the .NET package does). **Privacy manifests:** the plugin of Flutter and the module of
  React Native now declare `NSPrivacyCollectedDataTypeOtherDiagnosticData` (linked to the user, for the app's
  functionality, not for tracking) in their `PrivacyInfo.xcprivacy`; the Swift package and the .NET package have
  none. **What to do:** an app that uses the Swift package or the .NET package declares the same entry in its own
  privacy manifest and in its privacy label on the App Store; to send nothing of the device set `collectDeviceInfo`
  to `false`.

- **The data of a JVM, Linux, Windows, browser and Node.js program** (US 26.6.10): the `device_info` of every check now
  has the fields of the Catalogo that these platforms give (the list is in the README, "The data of the device"). The
  JVM, native Linux, native Windows and Node.js give the system and its version, the kind of device (`desktop`, and
  `server` for Node.js), the processor, the memory, the disk of the SDK's folder, the language and region and the free
  memory and disk; the JVM adds the screen when the program has made a window, native Linux and Node.js the
  kernel's release, native Windows the build. A page in a browser (Kotlin/JS and Kotlin/Wasm) gives the groups A to I
  of the column B that its browser tells: the platform, the processors, the screen and the viewport, the language,
  the time zone, the settings of the user (dark mode, reduced motion), the connection, the battery (read last, so a
  browser that never answers costs only the two battery fields), and its own description, with the brand of the
  browser from `navigator.userAgentData`. The browsers that lack a member leave its field out: Firefox and Safari have
  no `userAgentData`, so no `osName`, `browserName` or `browserVersion`, and only Chromium has `deviceMemory`,
  `connection` and the battery. The npm package finds out at `initialize` whether it runs in a page or in Node.js, and
  gives each its own fields. On Linux, and on Node.js on Linux, `osVersion` is the `VERSION_ID` of `/etc/os-release`
  and is left out where the file or the line is missing (a rolling distribution); Node.js on macOS has no
  `osVersion`, only the Darwin release in `kernelVersion`; on Windows, native or in Node.js, `osVersion` is the
  two first numbers (`10.0`), and the build is in `osBuild` (native) or `kernelVersion` (Node.js). **On native
  Windows `timeZone` is left out**, because Windows gives its own zone names, not the IANA ones, and
  `utcOffsetMinutes` stays. The disk fields are those of the volume of
  the SDK's folder (the nearest folder above it that exists), and none for Node.js with its files in memory. **Nothing
  new is asked of the app**: no permission and no dependency. **The SDK never starts AWT on the JVM**: starting it
  would show the process in the Dock and in Cmd-Tab on a Mac. It reads the four screen fields only from a program that
  has made an AWT or Swing window, after every other field, and leaves them out of any other (a server, a command line
  tool, `-Djava.awt.headless=true`, or a program that uses AWT only for a tray icon, the clipboard or JavaFX); there is
  nothing to set. The internal `platformDeviceInfoReaders` takes the
  SDK's folder as a parameter, and the Node.js `fs` declaration gains `statfsSync`; no public API changes. **What to
  do:** nothing; to send nothing of the device set `collectDeviceInfo` to `false`.

- **The last known position of the device, and the option `SquiddyOptions.collectLocation`** (US 26.6.11): the
  `device_info` of every check now has `latitude`, `longitude`, `accuracyMeters` and `locatedAt` (when the position was
  taken, RFC 3339 in UTC) where the platform has a position and **the app already has the permission to read it**. The
  four fields go together or not at all, and the SDK never asks for anything: it requests no permission, starts no
  detection and shows nothing to the user. **Android:** the newest last known position
  (`LocationManager.getLastKnownLocation`, no Google Play Services) among the providers that are on: either permission
  is enough (with `ACCESS_COARSE_LOCATION` alone, from Android 11 every provider answers with the exact value
  obfuscated by Android; before it, only `network` and `fused` are read).
  **The SDK's manifest still declares no location permission** (a test and `:r8-check` hold it): an app that wants the
  position declares one itself and asks its user. **iOS, iPadOS, tvOS and macOS:** `CLLocationManager.location`, read
  only while the authorization is «when in use» or «always»; the SDK never calls `requestWhenInUseAuthorization`,
  `requestAlwaysAuthorization`, `requestLocation` or `startUpdatingLocation`. **Browser:** the position the browser has
  in its cache, `getCurrentPosition` with `maximumAge: Infinity` and `timeout: 0`, called only when the Permissions API
  says that `geolocation` is `granted`; in `prompt`, in `denied`, or without the Permissions API the SDK does not call
  it, so no prompt appears. The JVM, native Linux and Windows, and Node.js have no position. A read that throws, a
  provider with no position and a position with no accuracy leave the four fields out, and the other data go on.
  `collectLocation = false` sends none of the four (the Java builder has `collectLocation(boolean)`, the Swift layer
  `SquiddyOptions.collectLocation`, the C library the key `collectLocation` of the options JSON, ABI 1.4: a boolean or
  null, anything else is refused, and the npm package, Flutter, React Native and .NET the option in their own form,
  `CollectLocation` in .NET); `collectDeviceInfo = false` sends no data of the device at all, the position included,
  whatever `collectLocation` says. **Apple privacy:** the SDK now references CoreLocation (the XCFramework, the macOS
  dylib and the Swift package link it; the .NET package names it in its native reference for iOS), and the two privacy
  manifests of Flutter and React Native declare `NSPrivacyCollectedDataTypePreciseLocation`, linked to the user, for the
  app's functionality and not for tracking. The reference to CoreLocation stays in the binary whatever `collectLocation`
  says. The API dumps (`squiddy/api`, `swift/api`), the documentation of the C header and `conformance/contract.json`
  change with it. **What to do:** to send no position set `collectLocation` to `false`; an app that sends it declares precise
  location in its App Store privacy label (in its own manifest, with the Swift or .NET package) and in the «Data safety»
  form of Google Play; an app that has no location purpose string (`NSLocationWhenInUseUsageDescription`) can set
  `collectLocation` to `false`, which stops the reading but not the reference to CoreLocation in the binary.

## [0.10.0] - 2026-12-09

### Added

- **The device in the registry of devices** (US 25.1.8): every check sends five more fields of the request,
  for the registry that an administrator reads in the dashboard of the configuration. `squiddy_id` is the installation
  id, always, also when the app gives its own `entityId` (the rollouts still bucket on `entity_id`); `sdk_version` is
  the SDK's version; `external_id` and `custom_attributes` come from the new option `callbacks`; `push_token` comes from
  `setPushToken`. A field the app does not give is left out. The SDK now reads and writes `installation.id` as it starts
  also when the app gives an `entityId`. **What to do:** nothing; an app that wants its devices to carry its user
  id and attributes implements `SquiddyCallbacks` (below).
- **`SquiddyOptions.callbacks`**, an interface `SquiddyCallbacks` with three methods that all have a default, so a
  Kotlin or Java class implements the ones it needs: `beforeCheck(): SquiddyDeviceData?`, called at the start of every
  check, which waits for it at most one second (a throw, a longer wait or `null` sends the last values it returned that
  the SDK could use, and the log says why); `onConfigurationReceived(configuration, notModified)` for every successful
  answer, the full configuration also for `not_modified`; `onConfigurationApplied(configuration, outcomes)` after the
  SDK applied it, when `config`, `gate` and `strings` hold it, with the outcomes of the commands of that check (see the
  commands, below). They run on threads of the SDK, one at a time for each method, and a method that throws is logged.
  The SDK leaves out an `externalId` over 256 characters and `customAttributes` that are not a valid JSON object
  (`{"plan": pro}` and `{"n": 01}` are not), hold a NUL or an unpaired surrogate in a key or a string, or take more
  than 32 KiB, with a line in the log, and never writes the values in it. The Java builder has `callbacks(...)`. The
  Swift layer, the C library, the npm package and the wrappers have them too, in their own form (below).
- **`Squiddy.squiddyId` and `Squiddy.setPushToken(token)`**: the id of the device in the registry, and the Firebase
  Cloud Messaging token of the installation, which the SDK sends in the checks and keeps in `push.token` in its
  directory for the next launch (`null` takes it back). `setPushToken` returns at once. `squiddyId` is read from memory
  once `config` has left `Pending`, also in an app started in the background: the SDK reads the installation id right
  after the stored configuration and before it serves it. Before that its first call finds the SDK's directory and
  reads (or creates) `installation.id` on the calling thread, and may wait as long as the disk does: the one member
  that can touch the disk, to read off the main thread.
- **Swift: `squiddy.squiddyId`, `squiddy.setPushToken(_:)` and `SquiddyOptions.callbacks`** (US 25.1.8). `callbacks`
  takes a `SquiddyCallbacks`, a struct of three optional closures: `beforeCheck: () throws -> SquiddyDeviceData?` (a
  throw is logged and the check sends the last values), `onConfigurationReceived: (configuration, notModified)` and
  `onConfigurationApplied: (configuration, outcomes)`, with the rules of the Kotlin callbacks. `SquiddyDeviceData` is
  the Kotlin class, built as `SquiddyDeviceData(externalId:customAttributes:)`. `squiddyId` is a `String`, like the
  Kotlin one, with the same first-call warning. The initializer of `SquiddyOptions` has three new parameters after
  `logger`, each with a default: `callbacks`, `showsBlockDialog` (US 25.2.4) and `commandsEnabled` (US 25.3.5), so
  Swift source compiles as it did. `swift/api/SquiddyCore.api` has the new declarations.
- **C library: ABI 1.1**, with four functions: `squiddy_init_with_callbacks`, which is `squiddy_init` with the three
  callbacks of the checks (`squiddy_before_check`, `squiddy_configuration_received`, `squiddy_configuration_applied`,
  and one `user_data`); `squiddy_device_data_set`, the answer of `before_check` with the device's data as JSON;
  `squiddy_squiddy_id`; and `squiddy_set_push_token`. The callbacks run on the thread of the instance's other callbacks,
  one at a time; `before_check` waits for its turn behind a running callback and for at most one second, and a
  program that gave no `before_check` is never waited for. The ABI minor
  goes from 0 to 1 and no function changes: a program built against 1.0 runs on the new library, and one that calls the
  new functions needs a library of 1.1 or higher (`squiddy_abi_version()`). The JNI form of the C API has the same four
  functions. **What to do:** nothing.
- **npm package: the option `callbacks`, `squiddyId()` and `setPushToken(token)`** (US 25.1.9), in
  `squiddy/api/js/squiddy.d.mts`. `callbacks` is a plain object of three optional functions with the rules of the
  Kotlin ones: `beforeCheck` returns a `SquiddyDeviceData`, `null`, or a promise of them, awaited one second at most;
  `onConfigurationReceived(configuration, notModified)` and `onConfigurationApplied(configuration, outcomes)`. They run
  in later tasks of the page's one thread. `squiddyId()` returns a promise of the id; `setPushToken(token?)` takes the
  page's Firebase Cloud Messaging token. The web package still has no push topic and no `handlePush`. **What to do:**
  nothing.
- **The wrappers: `squiddyId`, `setPushToken` and the option `callbacks`** (US 25.1.9) in Flutter, React Native, React
  and .NET, on every platform each runs on, the web included. An asynchronous `beforeCheck` (a `Future`, a `Promise`, a
  `Task`) is awaited one second at most, one answer at a time, without holding the app's main thread; a later answer
  is never used. `squiddyId` returns a `Future`, a `Promise` or a `Task`. Flutter on the web and React forward to the
  npm package. Each wrapper's changelog has its form. **What to do:** nothing.
- **The conformance kit: the cases of the device** (US 25.1.9): `device-data`, `device-data-timeout`,
  `device-data-failure`, `push-token` and `notifications`, with the steps `setPushToken`, `expectSquiddyId` and
  `expectCallbacks` and the scripted `callbacks` of `initialize`; the fake Squiddy logs the device's fields of every
  request. Every runner runs them, the web ones too (without the push topic), and the React hooks have a runner of the
  kit over the npm package.
- **A device that a targeted rule blocks** (US 25.2.4): the answer of Squiddy can carry, for one device, a
  block, settings and a debug flag that the rules of the configuration give it (`device` in the answer). A blocked
  device has the new gate `AppGate.Blocked(title, message)` whatever else the configuration says: **a block wins over a
  maintenance, and a maintenance over an update**. The texts are the rule's own: `null` when the rule gives none, empty
  when it gives an empty one (the SDK keeps the two apart, in the gate, in the stored record, in the Swift layer, the
  C library and the npm package), and the SDK has no text or translation of its own. The block survives a restart
  without a network, and a check that unblocks the device gives the configuration's own gate back. The settings and
  the debug flag of the rules replace the common ones in `RemoteConfiguration.serverApi`, key by key (the targeted
  value wins, with its own declared type and action; the keys only the rules give come after the common ones). On
  tvOS, macOS, the JVM, the web and the native programs the SDK shows no popup for a block (next entry): the app reads
  it in `gate`. **What to do:** an app that matches `AppGate` member by member adds the case `Blocked` (see
  `Changed`).
- **A popup for a blocked device, on Android and iOS** (US 25.2.4): while the gate is `AppGate.Blocked` the SDK shows
  a dialog with the rule's title and message, and nothing else (a text the rule leaves out is not shown, and the SDK
  puts none of its own in its place): no button, and neither the back key, a touch outside nor a swipe closes it; it
  goes away when the device is unblocked or the instance is closed. On Android it is the framework's `AlertDialog` on
  every started Activity of the app (no AndroidX needed); the Activity the app passes as the `context` of `initialize`
  counts as started, so an app whose first Activity is up before it initializes (a Flutter or React Native app) shows
  the dialog at once, without restarting, and the SDK holds that Activity only until it stops or is destroyed (and not
  at all with `showsBlockDialog` off); with another context, an Activity that is already started gets the dialog when it
  starts again. On iOS it is a window above the app's own on every scene in the foreground, which presents an alert
  without actions (an app without scenes gets one on its window), takes the key window from the app and makes the text
  field being edited give up the keyboard; the key goes back when the popup goes. Not in an app extension. With no
  text of at least one character (both `null` or empty) iOS shows a dark veil in place of the alert, which UIKit does
  not allow without text and without actions (see the US 25.2.5 entry). The option
  `SquiddyOptions.showsBlockDialog` (`true` by default; `showsBlockDialog(Boolean)` in the Java builder;
  `showsBlockDialog` in the Swift layer's `SquiddyOptions`) turns it off, for an app that shows the block in its own
  screen: the gate is `Blocked` either way. `onConfigurationApplied` is called after the popup has handled the gate.
  The iOS framework grows by about 345 KiB (5.9 to 6.3 MiB for the release slice of a device), most of it the
  Objective-C metadata of Kotlin/Native's UIKit bindings, which the SDK avoided until now. **What to do:** nothing,
  unless the app wants its own screen: then it sets `showsBlockDialog` to `false`.
- **C library: ABI 1.2** (US 25.2.4), with no new function: the gate of the values has the kind `"blocked"` (its
  `title` and `message` are `null` when the rule gives none), and the options accept `showsBlockDialog` (a boolean or
  `null`). The ABI minor goes from 1 to 2: a program built against 1.1 runs on the new library, and one that sets the
  option needs a library of 1.2 or higher. **What to do:** nothing; a program that reads the gate treats a kind it does
  not know as the block it is.
- **The wrappers: the gate `blocked`, the option `showsBlockDialog` and the targeted settings** (US 25.2.5)
  in Flutter, React Native, React and .NET, and the conformance contract: `AppGate.kind` has the member `blocked`
  (`AppGateKind.blocked`, `'blocked'`, `AppGateKind.Blocked`), with the `title` and `message` of the rule, `null` when
  the rule gives none and empty when it gives an empty one, and the option `showsBlockDialog` is in the contract
  (`SquiddyOptions.showsBlockDialog`, `ShowsBlockDialog` in .NET, a boolean; `null` or absent keeps the SDK's default,
  `true`). The settings and the debug flag of the targeted rules are in `serverApi`, merged by the SDK. Flutter, React
  Native and .NET on Android and iOS show the core's popup, and the option turns it off; on the web (the npm package,
  Flutter on the web, React) there is no popup, and no option to set (Flutter's is not used there): the page draws its
  own screen from the gate. On Android Flutter and React Native start the SDK with the Activity they are attached to
  (the SDK holds it only until it stops), so the popup shows at once; .NET MAUI shows it on the Activities that start
  after the SDK, so its guide has the app initialize in `MauiProgram`. The conformance kit has four new cases, `block`,
  `block-texts`, `block-without-dialog` and `targeted-settings`, five new answers built from the SDK's own messages
  (`recordings.json` records `origin: "built"` for them), and the step `expectConfig` can check `isDebugActive` and
  `settings`; every runner runs them. **A block without texts, on iOS:** UIKit does not allow an alert without text
  and without actions (`UIAlertController` asserts on one, and would abort the app at every start, since the block
  comes back from the stored record), so with no text of at least one character the popup shows no alert: its window
  stays above every other, with a dark veil like the dimming behind an alert, which stops every touch and the keyboard
  as the alert does, with no text of the SDK; the gate is the same (`null` stays `null`, empty stays empty), and the
  unblock removes the veil. With one text of at least one character the alert shows, and Android shows its dialog
  either way. **What to do:** an app that matches the gate member by member adds the case `blocked` (see `Changed`).
- **Commands: actions of the app that the configuration asks for, run once, with an outcome** (US 25.3.4):
  the configuration published in Squiddy can carry commands (`commands`, and `device.commands` for a device that a
  targeted rule takes): each is a name and parameters as JSON text, and the server never sends code. The app registers
  the code of a name with `Squiddy.registerCommand(name, handler)` (`SquiddyCommandHandler`, a functional interface
  that returns `SquiddyCommandResult.success(message)` or `failure(message)`; a handler that throws is a failure with
  the exception's message), and `unregisterCommand(name)` takes it away. The next check declares the names registered
  (`declared_commands`, as the app wrote them, in the order of the first registration), so the people who manage the
  configuration see which devices run them. When an answer carries a command, the SDK runs it on a thread of its own,
  one command at a time, in the order of the answer (the common ones, then the targeted ones): **a command runs once
  for each id**. The id is a hash of the command's name, parameters and run, so equal commands share it and raising the
  run in the dashboard (the button "Run again") gives a new one; the SDK writes the id down before it calls the
  handler, so a command is not run again in a later check, after a restart, or because the same id comes in `commands`
  and in `device.commands`, and an app closed while a handler runs does not run it twice. The outcome of each command
  (`Executed`, `Failed` with the message, `NotImplemented` when no handler has the name, which is final, or `Disabled`)
  goes to Squiddy in the next check (`command_outcomes`) and is not sent again once a check succeeded; a check that
  fails keeps the outcomes for the next one. A check carries at most 500 outcomes, the first recorded, and the rest
  follow, 500 at a time, in order; each message is cut to its first 256 characters (Unicode code points, never inside
  a surrogate pair) in the request, and the callback receives the whole message. `Squiddy.setCommandsEnabled(Boolean)`
  and `setCommandEnabled(name, Boolean)`, with the option `SquiddyOptions.commandsEnabled` (`true` by default;
  `commandsEnabled(Boolean)` in the Java builder) for the start, make commands wait: a command that arrives while it is
  off has the outcome `Disabled`, told once, and runs when it is turned on again. The SDK keeps the ids handled, what
  waits and the outcomes not yet delivered in a file `<hash>.commands` beside the stored configuration. **Two limits:**
  «once» holds for one instance with its commands file, and instances alive at once on the same file do not
  coordinate (the tabs of one origin, the processes of one app), so a command may run once for each live instance
  (on the web, once for each open tab), an instance may overwrite the handled ids and the pending outcomes of another,
  and a pending outcome is lost if its instance closes before its successful check (a command that must not repeat is
  written idempotent by the app); and a file that cannot be read counts as no file, with a line in the log, so the SDK
  starts again from nothing and handles again the commands still served. The Swift layer, the C library, the npm package
  and the wrappers have them too, in their own form (the next entry). `SquiddyCommandOutcomeKind` is a closed set
  (`docs/COMPATIBILITY.md`). **What to do:** nothing; an app registers its handlers right after it creates the
  instance, and keeps one instance per app and environment.
- **Commands in the Swift layer, the C library, the npm package and the wrappers** (US 25.3.5): the same
  four members and the option `commandsEnabled`, with the rules of the Kotlin ones (once for each id, one command at a
  time, in the order of the answer, no time limit for a handler, at most 500 outcomes in a check and 256 characters
  in a message, and the two limits of «once» that each README states in its own words), and the outcomes as the second
  argument of `onConfigurationApplied`. **Swift:** `registerCommand(_:handler:)` with a closure
  `(SquiddyCommand) throws -> SquiddyCommandResult` (an error it throws is a failure with its `localizedDescription`),
  `unregisterCommand(_:)`, `setCommandsEnabled(_:)`, `setCommandEnabled(_:isEnabled:)` and
  `SquiddyOptions.commandsEnabled`; `SquiddyCommand`, `SquiddyCommandResult`, `SquiddyCommandOutcome` and the enum
  `SquiddyCommandOutcomeKind`. **C: ABI 1.3**, with six functions (`squiddy_init_with_command_callbacks`,
  `squiddy_register_command`, `squiddy_unregister_command`, `squiddy_set_commands_enabled`,
  `squiddy_set_command_enabled`, `squiddy_command_result_set`) and the option `commandsEnabled` of the options JSON: a
  program built against 1.2 runs on the new library, and one that calls them needs a library of 1.3 or higher; the
  JNI form has the same functions. **npm package:** `registerCommand(name, handler)`, whose handler gives
  `{ isSuccess, message }` or a promise of it, `unregisterCommand`, `setCommandsEnabled`, `setCommandEnabled`, the
  option `commandsEnabled` and the classes `SquiddyCommand` and `SquiddyCommandOutcome` and the interface
  `SquiddyCommandResult`, in `squiddy/api/js/squiddy.d.mts`. **Flutter, React Native, React and .NET** (see their
  CHANGELOGs): the same members in their language, a handler that may be asynchronous (a `Future`, a promise, a
  `Task`) whose native wait has no time limit; the .NET package needs a C library of ABI 1.3, the one it carries. The
  conformance kit has the commands: the option `commandsEnabled`, the steps `registerCommands`, `unregisterCommand`,
  `setCommandsEnabled`, `setCommandEnabled` and `expectCommands`, `outcomes` in the `applied` events, `declaredCommands`
  and `commandOutcomes` in the request log, and four cases (`commands`, `commands-disabled`, `commands-off-at-start`
  and `commands-switches`) that every runner passes. **What to do:** nothing.
- **`SquiddyCallbacks.onConfigurationApplied` takes the outcomes of the commands** (US 25.3.4 and US 25.3.5): it is
  `onConfigurationApplied(configuration, outcomes)` on every platform, where `outcomes` are what the SDK did with the
  commands of that check (empty when there is none), with the whole message of each. The C library has it in
  `squiddy_configuration_applied_with_outcomes`, which `squiddy_init_with_command_callbacks` (ABI 1.3) takes, while
  `squiddy_configuration_applied` of `squiddy_init_with_callbacks` (ABI 1.1) keeps one JSON. **What to do:** nothing.

### Changed

- **`AppGate` has a new member, `Blocked`** (US 25.2.4 and US 25.2.5; before 1.0.0 a member of a closed set may come
  in a MINOR, and the compatibility policy asks for the way here). Code that matches the gate member by member no
  longer covers every case:
  - Kotlin: an exhaustive `when` over `AppGate`, a statement or an expression, does not compile against 0.10.0 until
    it names `is AppGate.Blocked`; compiled against 0.9.0 and run with 0.10.0, it throws `NoWhenBranchMatchedException`
    when the gate is the block.
  - Dart: a `switch` over `AppGateKind` without `blocked` does not compile (`non_exhaustive_switch_statement`).
  - C#: a `switch` expression over `AppGateKind` without `Blocked` compiles with the warning CS8509, and throws
    `SwitchExpressionException` when the gate is the block; a `switch` statement runs none of its cases.
  - TypeScript, in React Native and React: `AppGateKind` has `'blocked'`, so a `switch` that ends with a `never`
    check does not compile.
  - Swift (`as?`), Java (`instanceof`), the npm package (`kind` is a `string`) and the C library (`kind` is
    `"blocked"` from ABI 1.2): the block falls in the `default` or the last `else`.

  A `default` that shows the app leaves a blocked device usable wherever the SDK shows no popup: on every platform but
  Android and iOS, and on those too with `showsBlockDialog` set to `false`. **What to do:** add the case, which shows
  the block the app wants with the rule's `title` and `message` (`null` when the rule gives none); or, on Android and
  iOS, leave the SDK's popup and show nothing else. The SDK's own samples and wrappers handle it.
- **The constructor of `SquiddyOptions` has three new last parameters**, `callbacks` (US 25.1.8), `showsBlockDialog`
  (US 25.2.4) and `commandsEnabled` (US 25.3.4); before 1.0.0 a MINOR may break, and the compatibility policy asks for
  the way here. Kotlin source compiles as it did, because the parameters have a default, and so does Java source,
  because the builder has three new methods, `callbacks(...)`, `showsBlockDialog(...)` and `commandsEnabled(...)`. The
  constructor's signature in the class files changes, though, so Kotlin code compiled against 0.9.0 and run with
  0.10.0 fails with a `NoSuchMethodError`. **What to do:** recompile the Kotlin code that creates `SquiddyOptions`
  against 0.10.0; the SDK's own wrappers (Flutter, React Native, .NET) are built against the same version and need
  nothing.
- **The contract** `proto/squiddy/v1/config.proto` is the copy of the Squiddy commit `25d2317` on its `master` branch,
  with the fields `squiddy_id`, `external_id`, `custom_attributes`, `push_token`, `declared_commands`,
  `command_outcomes` and `sdk_version` of the request, and `device` (`DeviceDirectives`: the block, the settings, the
  debug flag and the commands of the targeted rules) and `commands` of the response. The public API dump
  (`squiddy/api`) and the Swift dump (`swift/api`) have the new members.
- **The documentation of `close` says what becomes of a file operation under way** (US 25.4.2), in the KDoc of
  `Squiddy.close`, the README («Threads»), the C header (`squiddy_close`, `squiddy_release`), the .NET `CloseAsync`,
  `Dispose`, `DisposeAsync` and README, and `conformance/contract.json`; the behavior does not change. `close` returns
  at once, without waiting for the disk. The updates, the commands and the push token each do their file work on their
  own, so more than one operation may be under way; each goes on to its end, which may come just after, and then the
  SDK starts no file operation of its own. The old text named one I/O thread and two files only, the installation id
  and the configuration; the commands file and the push token's file are written too. **What to do:** code that
  removes or moves the SDK's directory right after `close` or `Dispose` tries again for a moment, since Windows can
  refuse it while a write holds a file, or does it later, at the next start for instance, since on every platform a
  write still under way may create the directory again.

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

[0.12.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.12.0
[0.11.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.11.0
[0.10.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.10.0
[0.9.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.9.0
[0.8.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.8.0
[0.7.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.7.0
[0.6.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.6.0
[0.5.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.5.0
[0.4.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.4.0
[0.3.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.3.0
[0.2.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.2.0
[0.1.0]: https://central.sonatype.com/artifact/cloud.squiddy/squiddy/0.1.0
