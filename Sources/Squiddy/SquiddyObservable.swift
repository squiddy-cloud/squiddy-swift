import Combine
import SquiddyCore

extension Squiddy {
    /// The configuration to use and how it stands: `SquiddyState.Pending` until the stored configuration has been
    /// read or Squiddy has answered, then `SquiddyState.Ready` or `SquiddyState.Failed`. A failure never takes the
    /// configuration away: `Failed` keeps the last valid one, with the error next to it.
    ///
    /// Read its `value` at any time, observe it with `observe(_:)`, or iterate its `values` with `for await`. A check
    /// that confirms the configuration unchanged is not a change.
    public var config: SquiddyObservable<SquiddyState> {
        SquiddyObservable(read: { self.__config }, register: { self.__observeConfig(onChange: $0) })
    }

    /// Whether the app may be used, as the configuration of `config` says: `AppGate.None`, `AppGate.UpdateRequired`,
    /// `AppGate.Maintenance` or `AppGate.Blocked`, with the title and message Squiddy localized for the app (for
    /// `Blocked`, the title and message of the rule that blocks the device, which are `nil` when the rule gives none,
    /// and empty when the rule gives an empty one). **A blocked device is `Blocked` whatever else the configuration
    /// says; when an update is required and a maintenance halts the app at once, the gate is `Maintenance`**; both
    /// notices stay readable in `RemoteConfiguration.appUpdate` and `RemoteConfiguration.infoPoint`. A `switch` over
    /// the gate names `Blocked` too.
    ///
    /// It holds the gate of the configuration the app uses, received from Squiddy or read from the device, also after
    /// a failed update, and `None` while there is no configuration. It changes right after `config` does. On iOS the
    /// SDK shows its own popup while the gate is `Blocked`, unless `SquiddyOptions.showsBlockDialog` is `false`.
    public var gate: SquiddyObservable<AppGate> {
        SquiddyObservable(read: { self.__gate }, register: { self.__observeGate(onChange: $0) })
    }

    /// The localized strings of the configuration of `config`: looked up in the language the SDK asks Squiddy for,
    /// then in the configuration's default language. None while there is no configuration. It changes right after
    /// `config` does. To read one string now, call `string(key:)` or `string(key:fallback:)`.
    public var strings: SquiddyObservable<LocalizedStrings> {
        SquiddyObservable(read: { self.__strings }, register: { self.__observeStrings(onChange: $0) })
    }
}

/// A value of the SDK that changes over time: `Squiddy.config`, `Squiddy.gate` or `Squiddy.strings`. It is read at
/// once with `value`, observed with a callback, or iterated as an `AsyncStream`.
///
/// Like the Kotlin flow behind it, it delivers only changes, and a consumer slower than the changes gets the latest
/// value, not every one in between.
public struct SquiddyObservable<Value> {
    private let read: () -> Value
    private let register: (@escaping (Value) -> Void) -> SquiddyObservation

    init(read: @escaping () -> Value, register: @escaping (@escaping (Value) -> Void) -> SquiddyObservation) {
        self.read = read
        self.register = register
    }

    /// The value now.
    public var value: Value { read() }

    /// Calls `onChange` with the value now, then with every change, on the main thread, until the returned
    /// observation is cancelled. Observed from the main thread, the value now arrives before this returns.
    ///
    /// The observation keeps `onChange`, and whatever it holds, until it is cancelled, also after the instance is
    /// closed, when the value stops changing. Cancelled on the main thread, it guarantees that no callback runs after.
    ///
    /// - Parameter onChange: receives each value.
    /// - Returns: the observation, to cancel; it is a Combine `Cancellable`, so `AnyCancellable` can hold it.
    public func observe(_ onChange: @escaping (Value) -> Void) -> SquiddyObservation {
        register(onChange)
    }

    /// The value now, then every change, as an `AsyncStream` to iterate with `for await`:
    ///
    /// ```swift
    /// for await gate in squiddy.gate.values {
    ///     showScreen(for: gate)
    /// }
    /// ```
    ///
    /// Every access starts a stream of its own, which observes the value until the iteration ends or its task is
    /// cancelled. A stream kept in a variable keeps observing until it is released too, as every `AsyncStream` does.
    /// It keeps only the latest value that the iteration has not taken yet.
    public var values: AsyncStream<Value> {
        asyncStream(of: register)
    }
}

/// An `AsyncStream` of the values that `register` delivers: it starts one observation when the stream is created, and
/// cancels it when the stream ends, because the iteration stopped or its task was cancelled. It keeps only the latest
/// value the iteration has not taken yet, as the Kotlin flows do.
///
/// - Parameter register: starts an observation that calls its argument with each value.
/// - Returns: the stream.
func asyncStream<Value>(
    of register: (@escaping (Value) -> Void) -> Combine.Cancellable
) -> AsyncStream<Value> {
    AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
        let observation = register { value in continuation.yield(value) }
        continuation.onTermination = { _ in observation.cancel() }
    }
}

/// An observation is a Combine `Cancellable`: an app that uses Combine keeps it in an `AnyCancellable`.
extension SquiddyCore.SquiddyObservation: Combine.Cancellable {}
