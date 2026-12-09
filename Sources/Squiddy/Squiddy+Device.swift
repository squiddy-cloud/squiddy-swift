import Foundation
import SquiddyCore

extension Squiddy {
    /// Gives the SDK the push token of Firebase Cloud Messaging of this installation, so the registry of devices of the
    /// configuration can reach the device with a notification aimed at it. Every check from now on carries the token,
    /// and so does every check after a restart, until the app gives another or takes it back: the SDK keeps it in its
    /// directory. It does not start a check: the token goes with the next one.
    ///
    /// It returns at once, without waiting for the disk: the SDK writes the file on its own thread. Call it whenever
    /// Firebase hands the app a token (`messaging(_:didReceiveRegistrationToken:)`), the Firebase registration token
    /// and not the raw APNs one. After `close()` it does nothing.
    ///
    /// - Parameter token: the registration token, sent as it is; `nil` to send none and forget the saved one.
    public func setPushToken(_ token: String?) {
        __setPushTokenToken(token)
    }
}
