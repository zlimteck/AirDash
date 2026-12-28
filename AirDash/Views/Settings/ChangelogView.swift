import SwiftUI

private struct ChangelogEntry {
    let version: String
    let changes: [String]
}

private let changelog: [ChangelogEntry] = [
    ChangelogEntry(version: "1.0.17", changes: [
        "changelog.1_0_17.custom_domain",
        "changelog.1_0_17.quick_action"
    ]),
    ChangelogEntry(version: "1.0.16", changes: [
        "changelog.1_0_16.connect_shortcuts",
        "changelog.1_0_16.disconnect_shortcut"
    ]),
    ChangelogEntry(version: "1.0.15", changes: [
        "changelog.1_0_15.widget_app_group"
    ]),
    ChangelogEntry(version: "1.0.14", changes: [
        "changelog.1_0_14.resign_tunnel_bundle_id",
        "changelog.1_0_14.resign_app_group"
    ]),
    ChangelogEntry(version: "1.0.13", changes: [
        "changelog.1_0_13.export_compliance"
    ]),
    ChangelogEntry(version: "1.0.12", changes: [
        "changelog.1_0_12.ipad_sidebar",
        "changelog.1_0_12.live_activity",
        "changelog.1_0_12.quick_connect"
    ]),
    ChangelogEntry(version: "1.0.11", changes: [
        "changelog.1_0_11.history_opt_in",
        "changelog.1_0_11.temp_file_privacy",
        "changelog.1_0_11.privacy_policy_in_app",
        "changelog.1_0_11.dashboard_retry"
    ]),
    ChangelogEntry(version: "1.0.10", changes: [
        "changelog.1_0_10.switch_server_fix",
        "changelog.1_0_10.remember_last_device"
    ]),
    ChangelogEntry(version: "1.0.9", changes: [
        "changelog.1_0_9.native_vpn",
        "changelog.1_0_9.dashboard_tunnel_card",
        "changelog.1_0_9.direct_connect",
        "changelog.1_0_9.wireguard_credit"
    ]),
    ChangelogEntry(version: "1.0.8", changes: [
        "changelog.1_0_8.peak_hours",
        "changelog.1_0_8.comparison_history",
        "changelog.1_0_8.reliability_badges",
        "changelog.1_0_8.comparison_bandwidth",
        "changelog.1_0_8.widgets_redesign",
        "changelog.1_0_8.account_widget",
        "changelog.1_0_8.protocol_logos",
        "changelog.1_0_8.trademark_credits"
    ]),
    ChangelogEntry(version: "1.0.7", changes: [
        "changelog.1_0_7.history",
        "changelog.1_0_7.reliability",
        "changelog.1_0_7.trends",
        "changelog.1_0_7.best_server_scoring",
        "changelog.1_0_7.best_server_cache",
        "changelog.1_0_7.session_tap"
    ]),
    ChangelogEntry(version: "1.0.6", changes: [
        "changelog.1_0_6.recent_profiles",
        "changelog.1_0_6.spotlight",
        "changelog.1_0_6.siri_shortcuts",
        "changelog.1_0_6.favorite_badge",
        "changelog.1_0_6.per_account_prefs",
        "changelog.1_0_6.security",
        "changelog.1_0_6.widget_flags"
    ]),
    ChangelogEntry(version: "1.0.5", changes: [
        "changelog.1_0_5.multi_account",
        "changelog.1_0_5.devices",
        "changelog.1_0_5.dns_lists",
        "changelog.1_0_5.launch_screen"
    ]),
    ChangelogEntry(version: "1.0.4", changes: [
        "changelog.1_0_4.biometric_lock",
        "changelog.1_0_4.icon_picker",
        "changelog.1_0_4.comparison",
        "changelog.1_0_4.profile_history",
        "changelog.1_0_4.qr_code",
        "changelog.1_0_4.swipe_disconnect",
        "changelog.1_0_4.post_generation"
    ]),
    ChangelogEntry(version: "1.0.3", changes: [
        "changelog.1_0_3.widget",
        "changelog.1_0_3.server_detail",
        "changelog.1_0_3.ip_addresses",
        "changelog.1_0_3.dashboard",
        "changelog.1_0_3.network",
        "changelog.1_0_3.auto_refresh",
        "changelog.1_0_3.renewal",
        "changelog.1_0_3.vpn_import"
    ]),
    ChangelogEntry(version: "1.0.2", changes: [
        "changelog.1_0_2.notifications",
        "changelog.1_0_2.shortcuts",
        "changelog.1_0_2.changelog",
        "changelog.1_0_2.ipv6",
        "changelog.1_0_2.ping_fallback",
        "changelog.1_0_2.credits"
    ]),
    ChangelogEntry(version: "1.0.1", changes: [
        "changelog.1_0_1.quick_actions",
        "changelog.1_0_1.ping",
        "changelog.1_0_1.sort_ping",
        "changelog.1_0_1.sort_persistent",
        "changelog.1_0_1.favorites"
    ]),
    ChangelogEntry(version: "1.0.0", changes: [
        "changelog.1_0_0.initial"
    ])
]

struct ChangelogView: View {
    var body: some View {
        List {
            ForEach(changelog, id: \.version) { entry in
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(entry.changes, id: \.self) { change in
                            HStack(alignment: .top, spacing: 8) {
                                Text("·")
                                    .foregroundStyle(.secondary)
                                Text(LocalizedStringKey(change))
                                    .font(.subheadline)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("v\(entry.version)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .textCase(nil)
                }
            }
        }
        .navigationTitle("settings.changelog")
        .navigationBarTitleDisplayMode(.large)
    }
}
