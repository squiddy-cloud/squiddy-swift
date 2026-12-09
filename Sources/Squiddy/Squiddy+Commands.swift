import Foundation
import SquiddyCore

extension Squiddy {
    /// Registers the code of the commands named `name`: when an answer carries a command with that name, the SDK calls
    /// `handler` once, with the command, on a thread of its own (see `SquiddyCommandHandler`). The next check declares
    /// the name to Squiddy, where the people who manage the configuration see which devices run it. A handler
    /// registered under a name that already has one replaces it.
    ///
    /// The SDK does not check the name: a command has a name of 1 to 64 characters from `A-Z`, `a-z`, `0-9`, `.`, `_`
    /// and `-`, and Squiddy leaves out of its registry a name that is not one, which no command can then have.
    /// Register the handlers right after creating the instance, so the first check declares them and an answer that
    /// arrives early finds them. After `close()` it does nothing.
    ///
    /// ```swift
    /// let squiddy = try Squiddy.initialize(options)
    /// squiddy.registerCommand("clear-cache") { command in
    ///     try imageCache.clear(scope: command.params)
    ///     return .success("cache cleared")
    /// }
    /// ```
    ///
    /// **Once.** The SDK runs a command once for each id, and writes the id down before it calls the handler: a command
    /// does not run again in a later check, after the app restarts, or when the same id arrives in the common and in
    /// the targeted commands. «Once» holds for one instance of the SDK with its commands file: instances alive at once
    /// on the same file do not coordinate (the processes of one app). A command may run once for each live instance,
    /// an instance may overwrite the handled ids and the pending outcomes of another, and a pending outcome is lost if
    /// its instance closes before its successful check. Keep one instance per app and environment; a command that must
    /// not repeat across processes is written idempotent by the app.
    ///
    /// - Parameters:
    ///   - name: the name of the commands the handler runs, matched exactly (case included).
    ///   - handler: the app's code; an error it throws is a failure, with its `localizedDescription`.
    public func registerCommand(_ name: String, handler: @escaping SquiddyCommandHandler) {
        __registerCommandName(name, handler: kotlinCommandHandler(of: handler))
    }

    /// Takes the handler of `name` away: a command with that name is then `SquiddyCommandOutcomeKind.notImplemented`,
    /// and the next check no longer declares the name. A command already handled is not run again by registering the
    /// name later. Nothing happens when no handler has that name, and after `close()`.
    ///
    /// - Parameter name: the name given to `registerCommand(_:handler:)`.
    public func unregisterCommand(_ name: String) {
        __unregisterCommandName(name)
    }

    /// Turns the commands of every name on or off, `SquiddyOptions.commandsEnabled` being where they start. While they
    /// are off a command that arrives waits, whether or not its name is registered: its outcome is
    /// `SquiddyCommandOutcomeKind.disabled`, told once, and it runs when they are on again, at once, in the order it
    /// arrived; its outcome goes to Squiddy with the next check. A name turned off with `setCommandEnabled(_:isEnabled:)`
    /// keeps waiting. After `close()` it does nothing.
    ///
    /// - Parameter isEnabled: `false` to make every command wait.
    public func setCommandsEnabled(_ isEnabled: Bool) {
        __setCommandsEnabledIsEnabled(isEnabled)
    }

    /// Turns the commands named `name` on or off, as `setCommandsEnabled(_:)` does for all of them: the commands of a
    /// name run only when both are on. It may be called before the name is registered. After `close()` it does nothing.
    ///
    /// - Parameters:
    ///   - name: the name of the commands, matched exactly.
    ///   - isEnabled: `false` to make the commands of that name wait.
    public func setCommandEnabled(_ name: String, isEnabled: Bool) {
        __setCommandEnabledName(name, isEnabled: isEnabled)
    }
}

/// The closure for a command as the Kotlin code calls it: the command's fields in, and what the handler answered out.
/// Swift cannot throw into Kotlin, so the answer is `nil` for a success without a message, a `String` for a success
/// with one, and an `NSError` for a failure, whose localized description is the message. The result is an `Any?`
/// because the Kotlin signature names no Kotlin type, so that none reaches this layer (`ci/verify-swift-api.py`).
private func kotlinCommandHandler(of handler: @escaping SquiddyCommandHandler) -> (String, String, String?) -> Any? {
    return { id, name, params in
        do {
            let result = try handler(SquiddyCommand(id: id, name: name, params: params))
            return result.isSuccess ? result.message : failureError(message: result.message)
        } catch {
            return failureError(message: error.localizedDescription)
        }
    }
}

/// An error for a failed command, with `message` as its localized description when there is one.
private func failureError(message: String?) -> NSError {
    NSError(
        domain: "cloud.squiddy.sdk.command", code: 0,
        userInfo: message.map { [NSLocalizedDescriptionKey: $0] } ?? [:])
}
