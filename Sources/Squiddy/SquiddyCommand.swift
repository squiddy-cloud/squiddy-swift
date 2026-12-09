import Foundation

/// A command of the configuration, as the app's handler receives it: an action of the app that an administrator asked
/// the device to run, once. The server never sends code, only the name of a handler the app registered with
/// `Squiddy.registerCommand(_:handler:)` and the parameters the app knows how to read.
public struct SquiddyCommand: Equatable, Sendable {
    /// The identity of the command, an opaque string: Squiddy derives it from the command's name, parameters and run,
    /// so equal commands share it, and raising the run in the configuration gives the command a new one, which the SDK
    /// runs again. The SDK remembers the ids it has handled; the app does not need to.
    public let id: String

    /// The name the command was registered under: 1 to 64 characters from `A-Z`, `a-z`, `0-9`, `.`, `_` and `-`.
    public let name: String

    /// The parameters as JSON text, in the canonical form Squiddy sends (keys in order, no spaces); `nil` when the
    /// command has none. The app reads them as it likes: the SDK passes them on as they arrived.
    public let params: String?

    /// Makes a command, for a test of the app's handler. The SDK makes the ones the handler receives.
    public init(id: String, name: String, params: String? = nil) {
        self.id = id
        self.name = name
        self.params = params
    }
}

/// How a handler went: it `success` or it `failure`. A handler that throws counts as a failure, with the error's
/// `localizedDescription`; it may also return the failure itself, for an error it expects.
public struct SquiddyCommandResult: Equatable, Sendable {
    /// Whether the command did what it was asked: the outcome is `SquiddyCommandOutcomeKind.executed`; otherwise
    /// `.failed`.
    public let isSuccess: Bool

    /// What the app says about it, for the people who read the outcome in Squiddy's dashboard; `nil` for nothing. An
    /// empty message is a message. Squiddy keeps the first 256 characters of it, and the SDK sends no more: put no
    /// personal data in it, which the dashboard shows.
    public let message: String?

    private init(isSuccess: Bool, message: String?) {
        self.isSuccess = isSuccess
        self.message = message
    }

    /// The command ran and did what it was asked.
    ///
    /// - Parameter message: what to tell Squiddy about it; `nil` for nothing.
    public static func success(_ message: String? = nil) -> SquiddyCommandResult {
        SquiddyCommandResult(isSuccess: true, message: message)
    }

    /// The command ran and could not do what it was asked.
    ///
    /// - Parameter message: why it failed; `nil` for nothing.
    public static func failure(_ message: String? = nil) -> SquiddyCommandResult {
        SquiddyCommandResult(isSuccess: false, message: message)
    }
}

/// The app's code for one command: the SDK calls it once for each command it receives under the name it was registered
/// with (`Squiddy.registerCommand(_:handler:)`).
///
/// **Threads.** The SDK calls the closure on a thread of its own, one command at a time and in the order the commands
/// arrived, never on the thread that initialized it, and no other work of the SDK waits for it: a handler that blocks
/// holds the later commands, not the checks. Keep it short, and hand long work to the app's own queues.
///
/// **At most once.** The SDK writes the command's id down before it calls the closure, so an app that is closed while
/// the handler runs does not run the command again on its next start. That holds for one instance of the SDK with its
/// commands file: instances alive at once on the same file (the processes of one app) do not coordinate, so a command
/// may run once for each of them, and a command that must not repeat across them is written idempotent. A commands
/// file that cannot be read counts as no file, and the commands Squiddy still serves are handled again.
///
/// An error the closure throws is a failure, with the error's `localizedDescription`; the SDK catches it, and the app
/// goes on.
public typealias SquiddyCommandHandler = (_ command: SquiddyCommand) throws -> SquiddyCommandResult

/// How a command went on this device: what Squiddy is told, and what the callback of an applied check receives.
///
/// A closed set: a `switch` over it can name every case without a `default`, and from 1.0.0 a new case comes only in a
/// new major version (docs/COMPATIBILITY.md, «Closed sets»).
public enum SquiddyCommandOutcomeKind: String, CaseIterable, Sendable {
    /// The handler ran and reported success.
    case executed

    /// The handler ran and failed, or threw. The message says why.
    case failed

    /// The app has no handler registered under the command's name. The command is not run, now or later.
    case notImplemented

    /// The app turned commands off, for all of them or for this name: the command waits, and runs when turned on.
    case disabled
}

/// What the SDK did with one command of an answer, as `SquiddyCallbacks.onConfigurationApplied` reports it: the
/// outcome the SDK also tells Squiddy in a later check.
public struct SquiddyCommandOutcome: Equatable, Sendable {
    /// The id of the command (`SquiddyCommand.id`).
    public let id: String

    /// The name of the command.
    public let name: String

    /// How it went.
    public let kind: SquiddyCommandOutcomeKind

    /// What the handler said, as it said it: `.failed` carries the failure's message; `nil` when there is none.
    /// Squiddy is told only its first 256 characters; this is whole.
    public let message: String?

    /// Makes an outcome, for a test of the app's callback. The SDK makes the ones the callback receives.
    public init(id: String, name: String, kind: SquiddyCommandOutcomeKind, message: String? = nil) {
        self.id = id
        self.name = name
        self.kind = kind
        self.message = message
    }

    /// The outcome the Kotlin code describes with strings: its id, its name, its kind (the raw value of
    /// `SquiddyCommandOutcomeKind`) and, when it has one, its message. `nil` for anything else.
    init?(kotlinFields fields: [String]) {
        guard fields.count == 3 || fields.count == 4, let kind = SquiddyCommandOutcomeKind(rawValue: fields[2]) else {
            return nil
        }
        self.init(id: fields[0], name: fields[1], kind: kind, message: fields.count == 4 ? fields[3] : nil)
    }
}
