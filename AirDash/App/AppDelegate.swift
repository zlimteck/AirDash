import UIKit
import AppIntents

extension Notification.Name {
    static let shortcutAction     = Notification.Name("com.airdash.shortcutAction")
    static let openServer         = Notification.Name("com.airdash.openServer")
    static let showRecentProfiles = Notification.Name("com.airdash.showRecentProfiles")
}

final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        application.shortcutItems = Self.staticShortcuts
        AirDashShortcuts.updateAppShortcutParameters()
        Self.cleanUpLeftoverProfileTempFiles()
        return true
    }

    /// Defence in depth: shared/imported VPN profiles (private key included, for WireGuard)
    /// are written to a temp file only for the duration of the share/import handoff and
    /// deleted right after — this sweeps up anything a previous crash left behind before
    /// that cleanup could run.
    private static func cleanUpLeftoverProfileTempFiles() {
        let tmpDir = FileManager.default.temporaryDirectory
        guard let files = try? FileManager.default.contentsOfDirectory(at: tmpDir, includingPropertiesForKeys: nil) else { return }
        for file in files where ["conf", "ovpn"].contains(file.pathExtension.lowercased()) {
            try? FileManager.default.removeItem(at: file)
        }
    }

    // Lancement froid depuis une Quick Action — shortcut dans les options de connexion
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        if let shortcut = options.shortcutItem {
            let tab: Int = shortcut.type == ShortcutType.network ? 0 : 1
            UserDefaults.standard.set(tab, forKey: "pendingShortcutTab")
        }
        let config = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }

    // Fallback si le scene delegate ne traite pas l'action
    func application(
        _ application: UIApplication,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void
    ) {
        #if VPN_ENABLED
        if shortcutItem.type == ShortcutType.vpnConnect || shortcutItem.type == ShortcutType.vpnDisconnect {
            Task { @MainActor in
                await Self.handleVPNQuickAction(shortcutItem.type)
            }
            completionHandler(true)
            return
        }
        #endif
        let tab: Int
        switch shortcutItem.type {
        case ShortcutType.dashboard: tab = 1
        case ShortcutType.network:   tab = 0
        default: completionHandler(false); return
        }
        NotificationCenter.default.post(name: .shortcutAction, object: tab)
        completionHandler(true)
    }

    static let staticShortcuts: [UIApplicationShortcutItem] = [
        UIApplicationShortcutItem(
            type: ShortcutType.dashboard,
            localizedTitle: NSLocalizedString("tab.dashboard", comment: ""),
            localizedSubtitle: nil,
            icon: UIApplicationShortcutIcon(systemImageName: "person.crop.circle"),
            userInfo: nil
        ),
        UIApplicationShortcutItem(
            type: ShortcutType.network,
            localizedTitle: NSLocalizedString("tab.network", comment: ""),
            localizedSubtitle: nil,
            icon: UIApplicationShortcutIcon(systemImageName: "globe"),
            userInfo: nil
        )
    ]

    #if VPN_ENABLED
    /// Prepends a Connect/Disconnect entry to the Home Screen long-press menu, reflecting
    /// the tunnel's live status. Called by `VPNTunnelManager` on every status change — never
    /// shown until a tunnel has been saved at least once (nothing to toggle before that).
    @MainActor
    static func setVPNQuickAction(connected: Bool) {
        let vpnItem = UIApplicationShortcutItem(
            type: connected ? ShortcutType.vpnDisconnect : ShortcutType.vpnConnect,
            localizedTitle: NSLocalizedString(connected ? "quickaction.disconnect" : "quickaction.connect", comment: ""),
            localizedSubtitle: nil,
            icon: UIApplicationShortcutIcon(systemImageName: connected ? "lock.slash.fill" : "lock.shield.fill"),
            userInfo: nil
        )
        UIApplication.shared.shortcutItems = [vpnItem] + staticShortcuts
    }

    @MainActor
    static func clearVPNQuickAction() {
        UIApplication.shared.shortcutItems = staticShortcuts
    }

    /// Headless connect/disconnect from the Home Screen menu: resumes or stops the already
    /// saved tunnel profile, same as the Siri "Disconnect VPN" intent — never regenerates
    /// WireGuard keys (no UI available here to pick a server anyway).
    @MainActor
    static func handleVPNQuickAction(_ type: String) async {
        let tunnel = VPNTunnelManager.shared
        await tunnel.loadExistingManager()
        switch type {
        case ShortcutType.vpnConnect:
            guard tunnel.status != .connected, tunnel.status != .connecting else { return }
            try? await tunnel.connect()
        case ShortcutType.vpnDisconnect:
            guard tunnel.status == .connected || tunnel.status == .connecting else { return }
            await tunnel.disconnect()
        default:
            break
        }
    }
    #endif
}

enum ShortcutType {
    static let dashboard = "com.airdash.ios.dashboard"
    static let network   = "com.airdash.ios.network"
    #if VPN_ENABLED
    static let vpnConnect    = "com.airdash.ios.vpnConnect"
    static let vpnDisconnect = "com.airdash.ios.vpnDisconnect"
    #endif
}
