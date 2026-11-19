import Foundation
import SquiddyCore

extension Squiddy {
    /// Sets the language the SDK asks Squiddy for: `language`, for an app that lets its user choose one, or, with
    /// `nil`, the user's preferred language, which the SDK then follows again. It replaces `SquiddyOptions.language`.
    ///
    /// A language is sent as it is (a configuration may key its texts by `pt-br`), and checked as the option is. From
    /// the call on, `string(key:)` and `strings` read the strings in the new language, without waiting for Squiddy:
    /// the configuration holds every language of its dictionary. If the configuration held was not received in the
    /// new language, the SDK checks with Squiddy at once, whatever the refresh interval or the backoff say (but not
    /// within a `Retry-After`), so the titles and messages of `gate` arrive in it; in the background the check waits
    /// for the app to come back to the foreground. Setting the language the SDK already asks in changes nothing.
    ///
    /// - Parameter language: the language to ask Squiddy for, such as `"en"`; `nil` to follow the user's language.
    /// - Throws: `SquiddyLanguageError.invalidLanguage` when `language` is blank, with a message that says what to pass
    ///   instead; the language does not change.
    public func setLanguage(_ language: String?) throws {
        do {
            try __setLanguageLanguage(language)
        } catch {
            throw SquiddyLanguageError(kotlinError: error)
        }
    }
}

/// Why `Squiddy.setLanguage(_:)` refused a language.
///
/// A closed set: a `switch` over it can name every case without a `default`, and from 1.0.0 a new case comes only in a
/// new major version (docs/COMPATIBILITY.md, «Closed sets»).
public enum SquiddyLanguageError: Error, LocalizedError, Equatable {
    /// The language is blank. The message says what to pass instead.
    case invalidLanguage(message: String)

    /// The message of the error, for a log or for a developer.
    public var errorDescription: String? {
        switch self {
        case .invalidLanguage(let message):
            return message
        }
    }

    /// The error that the Kotlin code threw, as an `NSError` that carries the Kotlin exception, whose message it keeps.
    init(kotlinError: Error) {
        let nsError = kotlinError as NSError
        let exception = nsError.kotlinException as? KotlinThrowable
        self = .invalidLanguage(message: exception?.message ?? nsError.localizedDescription)
    }
}
