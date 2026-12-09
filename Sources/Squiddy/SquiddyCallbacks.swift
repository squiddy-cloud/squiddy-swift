import Foundation
import SquiddyCore

/// The app's hooks into the checks of the SDK: what it tells Squiddy about the device before a check, and what it
/// learns after one. Pass it in `SquiddyOptions.callbacks`; each closure is optional, so an app sets only the ones it
/// needs.
///
/// ```swift
/// options.callbacks = SquiddyCallbacks(
///     beforeCheck: { SquiddyDeviceData(externalId: session.userId, customAttributes: #"{"plan": "pro"}"#) },
///     onConfigurationApplied: { configuration, outcomes in
///         print("Squiddy sent \(configuration.version ?? "-"), \(outcomes.count) commands handled")
///     })
/// ```
///
/// **Threads.** The SDK calls the closures from threads of its own, never from the thread that initialized it and never
/// from two threads at once for the same closure. `beforeCheck` is awaited by the check, for at most one second; the
/// two notifications are delivered in order on another thread and are not awaited by anything, so a slow one delays
/// only the later notifications. A closure that throws, or `beforeCheck` that takes too long, is logged and the SDK
/// goes on. Hand what a closure receives to the main thread before you touch the interface.
///
/// **What a closure must not do.** Keep them quick, and do not call `Squiddy.close()` from `beforeCheck`. They have no
/// veto: nothing they return stops a check or changes the configuration.
public struct SquiddyCallbacks {
    /// Called at the start of every check (start-up, a return to the foreground, the periodic timer, a notification of
    /// Squiddy, `Squiddy.refresh()`) to learn who the user is and the attributes of the device: they go to the registry
    /// of devices of the configuration, where an administrator can find the device.
    ///
    /// The SDK waits at most one second for the answer. When the closure throws, or takes longer, or returns `nil`, the
    /// check sends the last values the closure returned that the SDK could use (none, at the first check), and a line
    /// of the log says why (except for `nil`, which is the normal "nothing changed").
    ///
    /// Returns the device's data; `nil` to keep the last valid values. `SquiddyDeviceData` with both fields `nil` tells
    /// Squiddy that the device has neither anymore (a user who logged out).
    public var beforeCheck: (() throws -> SquiddyDeviceData?)?

    /// Called for every successful answer of Squiddy, an unchanged configuration too, with the configuration the app
    /// uses: the full one, also when Squiddy answered `not_modified`. Read-only: it cannot change the configuration.
    /// It is not called for a check that failed.
    ///
    /// The closure receives the configuration Squiddy sent or confirmed, and `notModified`: `true` when Squiddy only
    /// confirmed the configuration the device already held.
    public var onConfigurationReceived: ((_ configuration: RemoteConfiguration, _ notModified: Bool) -> Void)?

    /// Called after the SDK has applied a successful answer: the configuration is saved, and `config`, `gate` and
    /// `strings` hold it. It is called for an unchanged configuration too, and never for a check that failed.
    ///
    /// The closure receives the configuration the app uses now, and the outcomes of the commands of this answer, in the
    /// order the SDK handled them: a command that ran, one with no handler, one that waits because commands are off.
    /// The outcomes are empty when the answer made the SDK handle none; a command that runs later, when the app turns
    /// commands on, is in no list. Each outcome has the whole message the handler gave, where the next check tells
    /// Squiddy its first 256 characters. The commands of the answer have been handled when the closure is called.
    public var onConfigurationApplied:
        ((_ configuration: RemoteConfiguration, _ outcomes: [SquiddyCommandOutcome]) -> Void)?

    /// Collects the closures; none by default.
    ///
    /// - Parameters:
    ///   - beforeCheck: the data of the device before each check.
    ///   - onConfigurationReceived: each successful answer of Squiddy.
    ///   - onConfigurationApplied: each answer once the SDK has applied it.
    public init(
        beforeCheck: (() throws -> SquiddyDeviceData?)? = nil,
        onConfigurationReceived: ((_ configuration: RemoteConfiguration, _ notModified: Bool) -> Void)? = nil,
        onConfigurationApplied:
            ((_ configuration: RemoteConfiguration, _ outcomes: [SquiddyCommandOutcome]) -> Void)? = nil
    ) {
        self.beforeCheck = beforeCheck
        self.onConfigurationReceived = onConfigurationReceived
        self.onConfigurationApplied = onConfigurationApplied
    }
}
