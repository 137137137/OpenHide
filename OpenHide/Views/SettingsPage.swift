import SwiftUI

struct SettingsPage: View {
    @Environment(AppModel.self) private var model

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                Button("Back", systemImage: "chevron.left") { model.page = .list }
                    .labelStyle(.iconOnly)
                    .buttonStyle(IconButtonStyle())
                    .keyboardShortcut(.cancelAction)
                    .help("Back to addresses")
                Text("OpenHide Settings")
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(height: 52)
            Divider()
            VStack(alignment: .leading, spacing: 16) {
                if let notice = model.notice {
                    Banner(text: notice, dismiss: model.dismissNotice)
                }
                HStack {
                    Text("Open at login")
                    Spacer()
                    Toggle("Open at login", isOn: Binding(get: { model.launchAtLogin }, set: model.setLaunchAtLogin))
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .controlSize(.small)
                }
                Divider()
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(model.account?.name.isEmpty == false ? model.account?.name ?? "" : "Apple Account")
                            .font(.body.weight(.medium))
                            .lineLimit(1)
                            .truncationMode(.tail)
                        if let appleID = model.account?.appleID, !appleID.isEmpty {
                            Text(appleID)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .help(appleID)
                        }
                    }
                    Spacer(minLength: 8)
                    Button("Sign Out", action: model.signOut)
                        .fixedSize()
                }
                Divider()
                Button("Manage in System Settings…", action: model.openSystemSettings)
                    .buttonStyle(.link)
            }
            .padding(Metrics.inset + 2)
            Divider()
            HStack {
                Text("OpenHide \(version)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Quit OpenHide") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
                    .controlSize(.small)
            }
            .padding(.horizontal, Metrics.inset + 2)
            .frame(height: 40)
        }
    }
}
