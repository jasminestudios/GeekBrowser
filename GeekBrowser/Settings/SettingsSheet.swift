import SwiftUI

/// Lean SwiftUI settings screen. Replaces the UIKit-era settings table; the
/// full appearance/keyboard/commands editors from the original app are layered
/// in later. Covers the preferences that change browsing behavior today.
struct SettingsSheet: View {
    @ObservedObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $settings.theme) {
                        Text("System").tag(Settings.Theme.auto)
                        Text("Light").tag(Settings.Theme.light)
                        Text("Dark").tag(Settings.Theme.dark)
                    }
                }

                Section("Search") {
                    Picker("Search Engine", selection: $settings.searchEngine) {
                        Text("Google").tag(Settings.SearchEngineMode.google)
                        Text("DuckDuckGo").tag(Settings.SearchEngineMode.duckduckgo)
                    }
                }

                Section("Browsing") {
                    Toggle("Request Desktop Site", isOn: $settings.desktopMode)
                    Toggle("Block Ads", isOn: $settings.adblock)
                }

                Section {
                    Text("Geek Browser")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
