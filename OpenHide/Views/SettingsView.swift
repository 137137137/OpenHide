import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Form {
            Section {
                Toggle("Open at Login", isOn: Binding(get: { model.launchAtLogin }, set: model.setLaunchAtLogin))
            }
            if let account = model.account {
                Section("Apple Account") {
                    LabeledContent {
                        Button("Sign Out", action: model.signOut)
                    } label: {
                        Text(account.name.isEmpty ? "Signed in" : account.name)
                        if !account.appleID.isEmpty {
                            Text(account.appleID)
                        }
                    }
                    Button("Open Hide My Email in System Settings…", action: model.openSystemSettings)
                }
            }
            Section {
                Button("Quit OpenHide") { NSApp.terminate(nil) }
            }
        }
        .formStyle(.grouped)
        .frame(width: 400)
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct SettingsRow: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        MenuRow(title: "Settings…") {
            NSApp.activate()
            openSettings()
        }
        .keyboardShortcut(",")
    }
}
