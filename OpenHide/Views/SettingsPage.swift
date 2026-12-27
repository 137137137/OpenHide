import SwiftUI

struct SettingsPage: View {
    @Environment(AppModel.self) private var model

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageHeader(title: "Settings")
            Divider()
            VStack(alignment: .leading, spacing: 16) {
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
                Button("Open in System Settings…", action: model.openSystemSettings)
            }
            .padding(Metrics.inset + 2)
            Divider()
            HStack {
                Text("OpenHide \(version)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, Metrics.inset + 2)
            .frame(height: 40)
        }
    }
}
