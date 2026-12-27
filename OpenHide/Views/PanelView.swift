import SwiftUI

struct PanelView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        content
            .frame(width: Metrics.width)
            .onAppear { model.panelOpened() }
    }

    @ViewBuilder
    private var content: some View {
        if model.page == .settings {
            SettingsPage()
        } else {
            switch model.phase {
            case .launching:
                ProgressView()
                    .controlSize(.small)
                    .frame(maxWidth: .infinity)
                    .frame(height: 96)
                    .accessibilityLabel("Loading")
            case .signedOut:
                Prompt(title: "Hide My Email", message: "Sign in to iCloud to get started.") {
                    Button {
                        model.beginSignIn()
                    } label: {
                        Text(model.isSigningIn ? "Signing In…" : "Sign In…")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(model.isSigningIn)
                }
            case .unavailable(.needsICloudPlus):
                Prompt(title: "Hide My Email", message: "This account doesn't have iCloud+.") {
                    switchAccount
                }
            case .unavailable(.webAccessOff):
                Prompt(title: "Hide My Email", message: "On your iPhone, turn on Access iCloud Data on the Web.") {
                    switchAccount
                }
            case .ready:
                if model.page == .all {
                    AllPage()
                } else {
                    HomePage()
                }
            }
        }
    }

    private var switchAccount: some View {
        Button {
            model.signOut()
            model.beginSignIn()
        } label: {
            Text("Use Another Account…")
                .frame(maxWidth: .infinity)
        }
    }
}

struct Prompt<Action: View>: View {
    @Environment(AppModel.self) private var model
    let title: String
    let message: String
    @ViewBuilder let action: Action

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                    Text(message)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let notice = model.notice {
                    Banner(text: notice)
                }
                action
                    .controlSize(.large)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Metrics.inset)
            Divider()
                .padding(.horizontal, Metrics.inset)
            MenuRow(title: "Settings…") { model.page = .settings }
                .padding(6)
        }
    }
}
