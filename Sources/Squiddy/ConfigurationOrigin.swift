import SquiddyCore

/// Where a configuration that is `SquiddyState.Ready` comes from.
///
/// A closed set: a `switch` over it can name every case without a `default`, and from 1.0.0 a new case comes only in a
/// new major version (docs/COMPATIBILITY.md, «Closed sets»).
public enum ConfigurationOrigin: String, CaseIterable {
    /// The archive on the device: the last configuration Squiddy sent, saved by an earlier run of the app and not
    /// confirmed by Squiddy since this start-up. It is what the app has before any network.
    case cache

    /// Squiddy, since this start-up: sent anew, or confirmed unchanged.
    case network

    /// The origin the Kotlin code names. It names each of its origins with the raw value of one of these, so the
    /// fallback is never taken.
    init(kotlinName: String) {
        self = ConfigurationOrigin(rawValue: kotlinName) ?? .network
    }
}

extension SquiddyState.Ready {
    /// Whether the configuration was read from the device's archive or sent or confirmed by Squiddy since start-up.
    public var origin: ConfigurationOrigin { ConfigurationOrigin(kotlinName: __origin) }
}
