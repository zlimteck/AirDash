import Foundation

// AirVPN API configuration — override via .xcconfig for CI/debug builds
enum APIConfig {
    static let defaultHost = "airvpn.org"
    private static let customHostKey = "customAPIHost"

    /// User-configurable host (Settings > Advanced Network), falls back to `defaultHost`.
    /// Lets users bypass DNS/network-level blocking of the default AirVPN domain.
    static var host: String {
        get {
            let stored = UserDefaults.standard.string(forKey: customHostKey)?.trimmingCharacters(in: .whitespacesAndNewlines)
            return (stored?.isEmpty == false ? stored : nil) ?? defaultHost
        }
        set {
            let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty || trimmed == defaultHost {
                UserDefaults.standard.removeObject(forKey: customHostKey)
            } else {
                UserDefaults.standard.set(trimmed, forKey: customHostKey)
            }
        }
    }

    static var isCustomHost: Bool {
        UserDefaults.standard.string(forKey: customHostKey)?.isEmpty == false
    }

    static var baseURL: URL {
        URL(string: "https://\(host)/api")!
    }

    static var generatorURL: URL {
        URL(string: "https://\(host)/api/generator/")!
    }

    // Rate limit: AirVPN bans IPs exceeding 600 req/10 min
    // These TTL values (in seconds) are deliberately conservative
    enum CacheTTL {
        static let publicStatus: TimeInterval = 60
        static let userInfo: TimeInterval = 20
        static let devices: TimeInterval = 60
    }
}
