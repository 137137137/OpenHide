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
                Prompt(title: "OpenHide", message: "Hide My Email, from your menu bar.") {
                    Button {
                        model.beginSignIn()
                    } label: {
                        Text(model.isSigningIn ? "Signing In…" : "Sign In with Apple Account…")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
                    .disabled(model.isSigningIn)
                }
            case .unavailable(.needsICloudPlus):
                Prompt(title: "iCloud+ Needed", message: "This account doesn't have iCloud+.") {
                    switchAccount
                }
            case .unavailable(.webAccessOff):
                Prompt(title: "Web Access Is Off", message: "On your iPhone, turn on Access iCloud Data on the Web.") {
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
            VStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                VStack(spacing: 3) {
                    Text(title)
                        .font(.title3.weight(.semibold))
                    Text(message)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let notice = model.notice {
                    Banner(text: notice)
                }
                action
                    .controlSize(.large)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 22)
            .padding(.bottom, 18)
            Divider()
                .padding(.horizontal, Metrics.inset)
            MenuRow(title: "Settings…") { model.page = .settings }
                .padding(6)
        }
    }
}
