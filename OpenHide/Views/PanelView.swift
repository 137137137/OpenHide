import SwiftUI

struct PanelView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        content
            .frame(width: Metrics.width)
            .animation(Motion.standard, value: model.phase)
            .onAppear { model.panelOpened() }
    }

    @ViewBuilder
    private var content: some View {
        switch model.phase {
        case .launching:
            ProgressView()
                .controlSize(.small)
                .frame(maxWidth: .infinity)
                .frame(height: 160)
                .accessibilityLabel("Loading")
                .transition(.opacity)
        case .signedOut(let expired):
            SignedOutView(expired: expired)
                .transition(.opacity)
        case .unavailable(let reason):
            UnavailableView(reason: reason)
                .transition(.opacity)
        case .ready:
            switch model.page {
            case .list: ListPage()
            case .settings: SettingsPage()
            }
        }
    }
}

struct SignedOutView: View {
    @Environment(AppModel.self) private var model
    let expired: Bool

    var body: some View {
        VStack(spacing: 16) {
            Notice(
                symbol: expired ? "clock.badge.exclamationmark" : "envelope.badge.shield.half.filled",
                title: expired ? "Your iCloud session ended" : "Hide My Email, one click away",
                message: "Sign in on Apple's own iCloud page. OpenHide never sees your password. It keeps only the session, in your Keychain."
            )
            Button(model.isSigningIn ? "Waiting for Sign-In…" : "Sign In with Apple Account…") {
                model.beginSignIn()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            Button("Quit OpenHide") { NSApp.terminate(nil) }
                .buttonStyle(.link)
                .font(.callout)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 28)
    }
}

struct UnavailableView: View {
    @Environment(AppModel.self) private var model
    let reason: Unavailable

    var body: some View {
        VStack(spacing: 16) {
            Notice(symbol: "envelope.badge.shield.half.filled", title: title, message: message)
            if reason == .needsICloudPlus, let link = URL(string: "https://www.apple.com/icloud/") {
                Link("Learn About iCloud+", destination: link)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
            HStack(spacing: 16) {
                Button("Use Another Account") {
                    model.signOut()
                    model.beginSignIn()
                }
                Button("Quit OpenHide") { NSApp.terminate(nil) }
            }
            .buttonStyle(.link)
            .font(.callout)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 28)
    }

    private var title: String {
        switch reason {
        case .needsICloudPlus: "Hide My Email isn't on this account"
        case .webAccessOff: "iCloud web access is off"
        }
    }

    private var message: String {
        switch reason {
        case .needsICloudPlus:
            "Hide My Email comes with iCloud+ and Apple One. This Apple Account doesn't have either yet."
        case .webAccessOff:
            "On your iPhone, open Settings, tap your name, then iCloud, and turn on Access iCloud Data on the Web. Then sign in again."
        }
    }
}
