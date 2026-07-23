//
//  Sparkle.swift
//  Topit
//
//  Local macOS 15 build: Sparkle auto-update removed.
//  Settings UI keeps the same shape without a remote updater.
//

import SwiftUI

/// Placeholder used where the original Sparkle updater controller was referenced.
final class UpdaterControllerStub {
    static let shared = UpdaterControllerStub()
    let updater = UpdaterStub()

    func checkForUpdates(_ sender: Any?) {
        updater.checkForUpdates()
    }
}

let updaterController = UpdaterControllerStub.shared

final class UpdaterStub {
    var automaticallyChecksForUpdates: Bool = false
    var automaticallyDownloadsUpdates: Bool = false
    var canCheckForUpdates: Bool = false

    func checkForUpdates() {
        // No-op in local builds without Sparkle.
    }
}

struct CheckForUpdatesView: View {
    init(updater: UpdaterStub) {}

    var body: some View {
        Button("Check for Updates…") {}
            .disabled(true)
            .help("Auto-update is not included in this local build.")
    }
}

struct UpdaterSettingsView: View {
    init(updater: UpdaterStub) {}

    var body: some View {
        SToggle("Automatically check for updates", isOn: .constant(false))
            .disabled(true)
        SDivider()
        SToggle("Automatically download updates", isOn: .constant(false))
            .disabled(true)
        Text("This is a local build for macOS 15 (Apple Silicon). Sparkle auto-update is disabled.")
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
