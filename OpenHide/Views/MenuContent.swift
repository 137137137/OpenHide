import SwiftUI

struct MenuContent: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        if let notice = model.notice {
            Text(notice)
            Divider()
        }
        switch model.phase {
        case .launching:
            Text("Loading…")
        case .signedOut:
            Button("Sign In with Apple Account…", action: model.beginSignIn)
        case .unavailable(.needsICloudPlus):
            Text("This account doesn't have iCloud+")
            Button("Use Another Account…", action: switchAccount)
        case .unavailable(.webAccessOff):
            Text("Turn on Access iCloud Data on the Web")
            Button("Use Another Account…", action: switchAccount)
        case .ready:
            Button("New Address", systemImage: "plus", action: create)
                .keyboardShortcut("n")
            Button("Search Addresses…", systemImage: "magnifyingglass", action: search)
                .keyboardShortcut("f")
            if !model.recent.isEmpty {
                Section("Recent") {
                    ForEach(model.recent) { alias in
                        Button {
                            model.copy(alias)
                        } label: {
                            Image(systemName: "doc.on.doc")
                            Text(alias.isUnnamed ? alias.address : alias.label)
                            Text(alias.isUnnamed ? "Created \(alias.label)" : alias.address)
                        }
                    }
                }
            }
        }
        Divider()
        Button("Settings…", systemImage: "gear") {
            NSApp.activate()
            openSettings()
        }
        .keyboardShortcut(",")
        Button("Quit OpenHide") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private func create() {
        Windows.shared.show("created", title: "New Address", content: CreatedView().environment(model))
        Task { await model.create() }
    }

    private func search() {
        model.query = ""
        model.panelOpened()
        Windows.shared.show("search", title: "Addresses", resizable: true, content: SearchView().environment(model))
    }

    private func switchAccount() {
        model.signOut()
        model.beginSignIn()
    }
}
