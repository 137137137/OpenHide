import SwiftUI

struct SettingsPage: View {
    @Environment(AppModel.self) private var model

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageHeader(title: "Settings")
            VStack(alignment: .leading, spacing: 12) {
                if let notice = model.notice {
                    Banner(text: notice)
                }
                HStack {
                    Text("Open at login")
                    Spacer()
                    Toggle("Open at login", isOn: Binding(get: { model.launchAtLogin }, set: model.setLaunchAtLogin))
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .controlSize(.small)
                }
                if let account = model.account {
                    Divider()
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(account.name.isEmpty ? "Apple Account" : account.name)
                                .lineLimit(1)
                            if !account.appleID.isEmpty {
                                Text(account.appleID)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .help(account.appleID)
                            }
                        }
                        Spacer(minLength: 8)
                        Button("Sign Out", action: model.signOut)
                            .fixedSize()
                    }
                }
            }
            .padding(.horizontal, Metrics.inset)
            .padding(.bottom, Metrics.inset)
            Divider()
                .padding(.horizontal, Metrics.inset)
            VStack(spacing: 0) {
                if model.account != nil {
                    MenuRow(title: "Open in System Settings…", action: model.openSystemSettings)
                }
                MenuRow(title: "Quit OpenHide", detail: version.isEmpty ? nil : "v\(version)") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .padding(6)
        }
    }
}
