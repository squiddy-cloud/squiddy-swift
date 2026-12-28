import Foundation
import SquiddyCore

/// What the app tells the SDK when it initializes it: where its Squiddy is, with which key, and who the app is.
///
/// The options are only collected here: `Squiddy.initialize(_:)` checks them, and throws
/// `SquiddyInitializationError.invalidOptions` with a message that says which option to fix. The app passes what the
/// SDK cannot find out by itself; the system gives the rest (the bundle id, the user's language), and the app may
/// override it.
///
/// How often the SDK checks the configuration while the app is in the foreground is not an option: the configuration
/// decides it, with the `refreshInterval` of its API block, and without one there is no periodic check, only the ones
/// at launch, on return to the foreground and on a notification of Squiddy.
///
/// ```swift
/// let options = SquiddyOptions(
///     host: "https://squiddy.example.com", apiKey: apiKey, appId: "my-app",
///     appVersion: "2026.11.17", appMode: "release")
/// ```
public struct SquiddyOptions {
    /// The base URL of the app's Squiddy server, such as `https://squiddy.example.com`: absolute, `http` or `https`,
    /// without credentials, query or fragment; a path prefix is allowed for a server behind a proxy.
    public var host: String

    /// The data-plane key of the Squiddy environment to read. It travels only in a request header: it never appears
    /// in a URL, in a log line or on disk. A key in an app is not a secret from whoever holds the app: it lets them
    /// read the configurations of that one environment, nothing else.
    public var apiKey: String

    /// The id of the app, as its configuration is published in Squiddy.
    public var appId: String

    /// The version of the running app, in the form `YYYY.MM.DD` (such as `2026.11.17`), which Squiddy compares as a
    /// number to pick the rules that apply.
    public var appVersion: String

    /// The mode the app runs in, as the configuration names it, such as `release` or `debug`.
    public var appMode: String

    /// The custom parameters the rules of a configuration target, sent as they are, in this order.
    public var customParams: [String]

    /// The app's identifier, overriding the main bundle's; `nil` keeps the main bundle's.
    public var bundleId: String?

    /// The language to ask the texts in, sent as it is; `nil` asks in the primary language of the user's first
    /// preferred language (`it` for `it-IT`), which the SDK follows while the app runs. `Squiddy.setLanguage(_:)`
    /// changes it later.
    public var language: String?

    /// The stable, opaque id a percentage rollout buckets this client on, in place of the id the SDK generates for the
    /// installation; `nil` keeps the generated one. It is sent exactly as given, so it must never change for the same
    /// user or installation, and should carry no personal data.
    public var entityId: String?

    /// The longest one call to Squiddy may take, in seconds, from connecting to the last byte: at least one
    /// millisecond. Squiddy is told the same limit. The app never waits for a call, so it only bounds how long a
    /// failing attempt holds the updates before the next one.
    public var timeout: TimeInterval

    /// The longest wait between a notification of Squiddy passed to `Squiddy.handlePush(_:)` and the check it asks for,
    /// in seconds: the SDK waits a random time between zero and this. Squiddy notifies every installation of the app at
    /// the same moment, and they all call with one key: the wait spreads their calls, so with the default minute a key
    /// holds about as many notified installations as its plan's calls a minute (1,200 on Free, 6,000 on Pro, 24,000 on
    /// Enterprise). Zero checks at once, for an app with few installations. Finite and not negative.
    public var pushRefreshJitter: TimeInterval

    /// Receives the SDK's log; `nil` logs nothing.
    public var logger: SquiddyLogger?

    /// The app's hooks into the checks: the data of the device before each one, and the configuration after each
    /// successful one; `nil` for none. See `SquiddyCallbacks`.
    public var callbacks: SquiddyCallbacks?

    /// Whether the SDK shows its own popup, without buttons and above every screen of the app, while the device is
    /// blocked by a targeted rule (`AppGate.Blocked`); `true` by default. Set it to `false` to show the block in the
    /// app's own screen: the gate is `AppGate.Blocked` either way. The popup shows only the title and the message the
    /// rule gives; the SDK has no text of its own. The popup becomes the key window and a text field that was being
    /// edited gives up the keyboard, until the device is unblocked. It is not shown on tvOS and macOS, nor in an app
    /// extension.
    public var showsBlockDialog: Bool

    /// Whether the SDK runs the commands of the configuration; `true` by default, because registering a handler with
    /// `Squiddy.registerCommand(_:handler:)` is already the app's consent. `false` makes every command wait, with the
    /// outcome `SquiddyCommandOutcomeKind.disabled`, until the app calls `Squiddy.setCommandsEnabled(_:)`.
    public var commandsEnabled: Bool

    /// Whether the SDK collects the data of the device and sends them with every check; `true` by default: the system
    /// and its version, and what the platform gives of the model, the screen and the language, as the Catalogo of the
    /// guide lists them. Squiddy keeps them in the device's row, where an administrator reads them and rules can target
    /// them. They are never written in the log. `false` sends none.
    public var collectDeviceInfo: Bool

    /// Whether the SDK sends the last known position of the device, with the data of the device; `true` by default.
    /// The position is `latitude`, `longitude`, `accuracyMeters` and `locatedAt`, which go together or not at all, and
    /// the SDK reads it only when the app is already authorized to use the location, «when in use» or «always»: it
    /// never asks for the authorization and never starts a detection. `false` sends none of the four. It changes
    /// nothing while `collectDeviceInfo` is `false`, which sends no data of the device at all.
    ///
    /// The SDK references CoreLocation to read the position, and the reference stays in the app's binary whatever this
    /// says: an app that sends the position declares precise location in its privacy manifest and label, and one
    /// without a location purpose string (`NSLocationWhenInUseUsageDescription`) can turn this off.
    public var collectLocation: Bool

    /// The timeout of a call when the app sets none: 10 seconds.
    public static var defaultTimeout: TimeInterval { Squiddy.companion.__defaultTimeout }

    /// The push refresh jitter when the app sets none: 60 seconds, over which the checks of the installations that
    /// Squiddy notified at once spread evenly.
    public static var defaultPushRefreshJitter: TimeInterval { Squiddy.companion.__defaultPushRefreshJitter }

    /// Collects the options. Only the first five have no default; the others are named when they are needed.
    ///
    /// - Parameters:
    ///   - host: the base URL of the app's Squiddy server.
    ///   - apiKey: the data-plane key of the Squiddy environment to read.
    ///   - appId: the id of the app.
    ///   - appVersion: the version of the running app, `YYYY.MM.DD`.
    ///   - appMode: the mode the app runs in.
    ///   - customParams: the custom parameters; none by default.
    ///   - bundleId: the app's identifier; the main bundle's by default.
    ///   - language: the language of the texts; the user's by default.
    ///   - entityId: the id a rollout buckets this client on; the installation's by default.
    ///   - timeout: the longest one call may take, in seconds; `defaultTimeout` by default.
    ///   - pushRefreshJitter: the longest random wait before the check a notification of Squiddy asks for, in seconds;
    ///     `defaultPushRefreshJitter` by default.
    ///   - logger: receives the SDK's log; none by default.
    ///   - callbacks: the app's hooks into the checks; none by default.
    ///   - showsBlockDialog: whether the SDK shows its popup of a blocked device; `true` by default.
    ///   - commandsEnabled: whether the SDK runs the commands of the configuration; `true` by default.
    ///   - collectDeviceInfo: whether the SDK collects the data of the device and sends them with every check; `true`
    ///     by default.
    ///   - collectLocation: whether the SDK also sends the last known position, where the app is already authorized to
    ///     read it; `true` by default.
    public init(
        host: String,
        apiKey: String,
        appId: String,
        appVersion: String,
        appMode: String,
        customParams: [String] = [],
        bundleId: String? = nil,
        language: String? = nil,
        entityId: String? = nil,
        timeout: TimeInterval = SquiddyOptions.defaultTimeout,
        pushRefreshJitter: TimeInterval = SquiddyOptions.defaultPushRefreshJitter,
        logger: SquiddyLogger? = nil,
        callbacks: SquiddyCallbacks? = nil,
        showsBlockDialog: Bool = true,
        commandsEnabled: Bool = true,
        collectDeviceInfo: Bool = true,
        collectLocation: Bool = true
    ) {
        self.host = host
        self.apiKey = apiKey
        self.appId = appId
        self.appVersion = appVersion
        self.appMode = appMode
        self.customParams = customParams
        self.bundleId = bundleId
        self.language = language
        self.entityId = entityId
        self.timeout = timeout
        self.pushRefreshJitter = pushRefreshJitter
        self.logger = logger
        self.callbacks = callbacks
        self.showsBlockDialog = showsBlockDialog
        self.commandsEnabled = commandsEnabled
        self.collectDeviceInfo = collectDeviceInfo
        self.collectLocation = collectLocation
    }
}

/// Receives one line of the SDK's log, for the app to route to its own logging (`os_log`, `Logger`, …): how much it
/// matters, what happened, in English and without the API key, and the failure behind it, when there is one.
///
/// It is called from the SDK's own threads, so it must be safe to call from any thread, and return quickly.
public typealias SquiddyLogger = (_ level: SquiddyLogLevel, _ message: String, _ cause: Error?) -> Void

/// How much a line of the SDK's log matters.
///
/// A closed set: a `switch` over it can name every case without a `default`, and from 1.0.0 a new case comes only in a
/// new major version (docs/COMPATIBILITY.md, «Closed sets»).
public enum SquiddyLogLevel: String, CaseIterable {
    /// The description of each check's call to Squiddy: the request line and headers, then the response status and
    /// headers. The API key is always replaced by a placeholder. A line per header, so meant for development only.
    /// Also a line for each notification handled, one for an upload of the SDK's diagnostics that failed and, on the
    /// one instance in ten that measures its performance, how long its work took.
    case debug

    /// A problem the SDK recovered from, which the app may want to know about: a stored configuration it could not
    /// read or save, an installation id it had to replace, a check that failed, the updates stopped by an unexpected
    /// failure.
    case warning

    /// The level the Kotlin code names. It names each of its levels with the raw value of one of these, so the
    /// fallback to `warning` is never taken.
    init(kotlinName: String) {
        self = SquiddyLogLevel(rawValue: kotlinName) ?? .warning
    }
}
