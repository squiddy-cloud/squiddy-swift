@_exported import SquiddyCore
import Foundation

extension Squiddy {
    /// Initializes the SDK: checks `options`, then starts serving the configuration of the app.
    ///
    /// Call it once per app and Squiddy environment, for example at launch, and keep the instance. The SDK reads the
    /// identifier of the main bundle as the bundle id (unless `options.bundleId` overrides it) and the first of the
    /// user's preferred languages (unless the app chooses one), which it reads again when the system posts
    /// `NSCurrentLocaleDidChangeNotification` and before every call. It keeps its files in Application Support, which
    /// it excludes from the backups: in `Library/Application Support/squiddy` on iOS, and in
    /// `Library/Application Support/<bundle id>/squiddy` on macOS, out of Time Machine. On tvOS, whose apps may write
    /// only to Caches, in `Library/Caches/squiddy`, which tvOS may purge while the app is not running.
    ///
    /// It returns at once and reads and writes no file on the calling thread: the SDK creates its directory, if
    /// needed, excludes it from the backups, reads the stored configuration and calls Squiddy in the background, and
    /// the outcome arrives in `config`, which is `SquiddyState.Pending` until the stored configuration is read. The
    /// SDK checks the configuration while the app is in the foreground: at once, whenever the app comes back from the
    /// background, and, if the configuration asks for it with the `refreshInterval` of its API block, once every that
    /// many seconds; never in the background. On macOS the app is in the foreground while one of its windows is visible
    /// on the screen.
    ///
    /// - Parameter options: where the app's Squiddy is, with which key, and who the app is.
    /// - Returns: the running instance; the app calls `close()` when it no longer needs it.
    /// - Throws: `SquiddyInitializationError.invalidOptions` when an option is not valid, with a message that names
    ///   it and says what is expected (it never quotes the key); `SquiddyInitializationError.storageUnavailable`
    ///   when the system states no directory for the SDK's files (Application Support, Caches on tvOS), which it
    ///   always does.
    public static func initialize(_ options: SquiddyOptions) throws -> Squiddy {
        do {
            return try companion.__initializeHost(
                options.host,
                apiKey: options.apiKey,
                appId: options.appId,
                appVersion: options.appVersion,
                appMode: options.appMode,
                customParams: options.customParams,
                bundleId: options.bundleId,
                language: options.language,
                entityId: options.entityId,
                timeoutSeconds: options.timeout,
                pushRefreshJitterSeconds: options.pushRefreshJitter,
                logger: options.logger.map(kotlinLogger(of:)),
                beforeCheck: options.callbacks?.beforeCheck.map(kotlinBeforeCheck(of:)),
                onConfigurationReceived: options.callbacks?.onConfigurationReceived.map { received in
                    { configuration in received(configuration, false) }
                },
                onConfigurationConfirmed: options.callbacks?.onConfigurationReceived.map { received in
                    { configuration in received(configuration, true) }
                },
                onConfigurationApplied: options.callbacks?.onConfigurationApplied.map(kotlinApplied(of:)),
                onServerUnreachable: options.callbacks?.onServerUnreachable.map(kotlinUnreachable(of:)),
                showsBlockDialog: options.showsBlockDialog,
                commandsEnabled: options.commandsEnabled,
                collectDeviceInfo: options.collectDeviceInfo,
                collectLocation: options.collectLocation
            )
        } catch {
            throw SquiddyInitializationError(kotlinError: error)
        }
    }
}

/// Why `Squiddy.initialize(_:)` refused to start the SDK.
///
/// A closed set: a `switch` over it can name every case without a `default`, and from 1.0.0 a new case comes only in a
/// new major version (docs/COMPATIBILITY.md, «Closed sets»).
public enum SquiddyInitializationError: Error, LocalizedError, Equatable {
    /// An option is not valid. The message names the option and says what is expected; it never quotes the API key
    /// or a host with a secret in it.
    case invalidOptions(message: String)

    /// The system states no directory for the app where the SDK keeps its files: Application Support, or Caches on
    /// tvOS. Every Apple platform always states one.
    case storageUnavailable(message: String)

    /// The message of the error, for a log or for a developer.
    public var errorDescription: String? {
        switch self {
        case .invalidOptions(let message), .storageUnavailable(let message):
            return message
        }
    }

    /// The error that the Kotlin code threw, as an `NSError` that carries the Kotlin exception: an
    /// `IllegalArgumentException` is an invalid option, an `IllegalStateException` a missing directory.
    init(kotlinError: Error) {
        let nsError = kotlinError as NSError
        let exception = nsError.kotlinException as? KotlinThrowable
        let message = exception?.message ?? nsError.localizedDescription
        if exception is KotlinIllegalArgumentException {
            self = .invalidOptions(message: message)
        } else {
            self = .storageUnavailable(message: message)
        }
    }
}

/// The SDK's logger as the Kotlin code calls it: the level by name, and the failure as an `NSError`.
private func kotlinLogger(of logger: @escaping SquiddyLogger) -> (String, String, Error?) -> Void {
    return { levelName, message, cause in
        logger(SquiddyLogLevel(kotlinName: levelName), message, cause)
    }
}

/// The closure for `beforeCheck` as the Kotlin code calls it. Swift cannot throw into Kotlin, so the closure returns
/// what it got: the data of the device or `nil`, or, when the app's closure threw, the error as an `NSError`, which
/// the Kotlin code throws as an exception of the callback and the SDK logs. The result is an `Any?` because the Kotlin
/// signature names no Kotlin type, so that none reaches this layer (`ci/verify-swift-api.py`).
private func kotlinBeforeCheck(of beforeCheck: @escaping () throws -> SquiddyDeviceData?) -> () -> Any? {
    return {
        do {
            return try beforeCheck()
        } catch {
            return error as NSError
        }
    }
}

/// The closure for `onConfigurationApplied` as the Kotlin code calls it: the outcomes of the commands arrive as lists
/// of strings (id, name, kind, and the message when there is one), which the layer reads as `SquiddyCommandOutcome`s.
private func kotlinApplied(
    of applied: @escaping (RemoteConfiguration, [SquiddyCommandOutcome]) -> Void
) -> (RemoteConfiguration, [[String]]) -> Void {
    return { configuration, fields in
        applied(configuration, fields.compactMap(SquiddyCommandOutcome.init(kotlinFields:)))
    }
}

/// The closure for `onServerUnreachable` as the Kotlin code calls it: the failures in a row arrive as an `NSNumber`,
/// which the layer reads as an `Int`. The error is already a Swift `Error` of its own type (`SquiddyErrors.swift`).
private func kotlinUnreachable(
    of unreachable: @escaping (SquiddyError, Int) -> Void
) -> (SquiddyError, NSNumber) -> Void {
    return { error, consecutiveFailures in
        unreachable(error, consecutiveFailures.intValue)
    }
}
