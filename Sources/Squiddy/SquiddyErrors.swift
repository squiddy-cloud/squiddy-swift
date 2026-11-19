import Foundation
import SquiddyCore

/// Why a call to Squiddy produced no configuration, as `SquiddyState.Failed.error` carries it: a Swift `Error`, whose
/// type tells what happened.
///
/// ```swift
/// switch failed.error {
/// case let rateLimited as SquiddyError.RateLimited: retry(after: rateLimited.retryAfter)
/// case is SquiddyError.TenantSuspended: tellSomeone()
/// default: break
/// }
/// ```
///
/// The types: `Unauthenticated`, `AppNotPublished`, `InvalidRequest`, `IncompleteConfiguration`, `TenantSuspended`,
/// `RateLimited` and `ServerError` when Squiddy refused the call; `Network` and `Timeout` when no answer arrived;
/// `MalformedResponse` when the answer cannot be read. The message never contains the API key.
///
/// The conformances are declared here, for the Kotlin type of the SDK's own framework, so the names are qualified with
/// their modules: that tells Swift the conformance is meant, not an accident a later framework could contradict.
extension SquiddyCore.SquiddyError: Swift.Error, Foundation.LocalizedError {
    /// The message of the error: what happened, quoting Squiddy's own message and codes when there are some.
    public var errorDescription: String? { message }

    /// The failure underneath, when there is one: the network's error for `Network` and `Timeout`, the decoder's for
    /// `MalformedResponse`.
    public var underlyingError: Error? { cause?.asError() }
}

extension SquiddyError.RateLimited {
    /// How long to wait before calling again, in seconds, read from Squiddy's `Retry-After`; `nil` when the answer had
    /// none in seconds. The SDK itself waits for it before its next call.
    public var retryAfter: TimeInterval? { __retryAfter?.doubleValue }
}

extension SquiddyError.ServerError {
    /// The exception code Squiddy sent (5000, or one this version of the SDK does not know); `nil` when the answer
    /// carried none.
    public var exceptionCode: Int? { __exceptionCode?.intValue }
}

/// A setting was read as a type its value does not have, by `ServerSetting.asInt()`, `asDouble()` or `asBoolean()`:
/// a Swift `Error` whose `key` names the setting.
extension SquiddyCore.SettingTypeException: Swift.Error, Foundation.LocalizedError {
    /// The message: the setting, the type asked for, the value and the type the configuration declares.
    public var errorDescription: String? { message }
}

extension ServerSetting {
    /// The value as a whole number: ASCII digits, with an optional leading `+` or `-`, within the range of a 32-bit
    /// integer. **The value decides, not the declared type.**
    ///
    /// - Returns: the number.
    /// - Throws: `SettingTypeException` if the value is not such a number: a decimal, a blank or padded value, digits
    ///   of another script, or a number out of range.
    public func asInt() throws -> Int {
        Int(try rethrowingKotlinException { try __asInt() })
    }

    /// The value as a decimal number: ASCII digits with an optional sign, fraction and exponent (`3`, `-0.5`, `.5`,
    /// `1e3`), finite. **The value decides, not the declared type.**
    ///
    /// - Returns: the number.
    /// - Throws: `SettingTypeException` if the value is not such a number: a blank or padded value, a comma as the
    ///   decimal separator, `NaN`, an infinity, a number too large to be finite, a hexadecimal or suffixed literal.
    public func asDouble() throws -> Double {
        try rethrowingKotlinException { try __asDouble() }
    }

    /// The value as a flag: `true` or `false`, in any case. **The value decides, not the declared type.**
    ///
    /// - Returns: the flag.
    /// - Throws: `SettingTypeException` if the value is anything else: `1`, `0`, `yes`, a blank or padded value.
    public func asBoolean() throws -> Bool {
        try rethrowingKotlinException { try __asBoolean() }
    }
}

/// Runs `body`, a call into the Kotlin code, and throws the Kotlin exception itself, a Swift `Error` of its own type,
/// instead of the `NSError` that carries it out of Kotlin.
private func rethrowingKotlinException<Result>(_ body: () throws -> Result) throws -> Result {
    do {
        return try body()
    } catch {
        throw ((error as NSError).kotlinException as? Error) ?? error
    }
}
