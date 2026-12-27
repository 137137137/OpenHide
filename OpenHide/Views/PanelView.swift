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
            case .list: HomePage()
            case .all: AllPage()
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
                title: expired ? "Signed out" : "Hide My Email",
                message: "Your password stays with Apple."
            )
            Button(model.isSigningIn ? "Signing In…" : "Sign In…") {
                model.beginSignIn()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            Button("Quit") { NSApp.terminate(nil) }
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
            Notice(title: title, message: message)
            if reason == .needsICloudPlus, let link = URL(string: "https://www.apple.com/icloud/") {
                Link("Learn About iCloud+", destination: link)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
            HStack(spacing: 16) {
                Button("Switch Account") {
                    model.signOut()
                    model.beginSignIn()
                }
                Button("Quit") { NSApp.terminate(nil) }
            }
            .buttonStyle(.link)
            .font(.callout)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 28)
    }

    private var title: String {
        switch reason {
        case .needsICloudPlus: "Needs iCloud+"
        case .webAccessOff: "Web access is off"
        }
    }

    private var message: String {
        switch reason {
        case .needsICloudPlus:
            "Hide My Email is part of iCloud+."
        case .webAccessOff:
            "On your iPhone, turn on Access iCloud Data on the Web."
        }
    }
}
