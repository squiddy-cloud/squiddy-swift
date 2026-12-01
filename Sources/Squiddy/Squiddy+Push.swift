import Foundation
import SquiddyCore

extension Squiddy {
    /// Handles a remote notification the app received, as `application(_:didReceiveRemoteNotification:
    /// fetchCompletionHandler:)` hands it over on iOS and tvOS, and `application(_:didReceiveRemoteNotification:)` of
    /// `NSApplicationDelegate` on macOS: when it is a notification of Squiddy (its key `squiddy` is `refresh`) for
    /// this instance, checks the configuration with Squiddy after a random delay between zero and
    /// `SquiddyOptions.pushRefreshJitter`, and returns `true`. Any other notification is left to the app: nothing
    /// happens and it returns `false`.
    ///
    /// Squiddy sends a data-only message of Firebase Cloud Messaging to `pushTopic`, which reaches iOS, tvOS and macOS
    /// through APNs with `content-available`, so an iOS app receives it in the background too, and a Mac app while it
    /// runs. Only the entries whose key and value are both strings are read, as Firebase delivers a message's data;
    /// `aps` and the other dictionaries are left out.
    ///
    /// The check follows the rules of the updates: never before a `Retry-After` or the backoff of a failure end, and
    /// never after `SquiddyError.Unauthenticated` until `refresh()` is called. Notifications received before the check
    /// starts are answered by that one check. It returns at once; the outcome arrives in `config`. iOS gives an app
    /// woken by a notification about 30 seconds: a check due later is made when the app runs again.
    ///
    /// - Parameter userInfo: the notification's dictionary.
    /// - Returns: `true` when the notification was Squiddy's, for this instance.
    @discardableResult
    public func handlePush(_ userInfo: [AnyHashable: Any]) -> Bool {
        var data: [String: String] = [:]
        for (key, value) in userInfo {
            if let key = key as? String, let value = value as? String {
                data[key] = value
            }
        }
        return __handlePushData(data)
    }
}
