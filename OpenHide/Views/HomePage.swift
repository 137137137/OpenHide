import SwiftUI

struct HomePage: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                if let notice = model.notice {
                    Banner(text: notice)
                        .transition(.opacity)
                }
                if model.draft != nil {
                    DraftCard()
                        .transition(.opacity)
                } else {
                    Button {
                        withAnimation(Motion.standard) { model.beginDraft() }
                    } label: {
                        Text("New Address")
                            .frame(maxWidth: .infinity)
                    }
                    .controlSize(.large)
                    .keyboardShortcut("n")
                    .transition(.opacity)
                }
            }
            .padding(Metrics.inset)
            Divider()
                .padding(.horizontal, Metrics.inset)
            recent
                .padding(6)
            Divider()
                .padding(.horizontal, Metrics.inset)
            VStack(spacing: 0) {
                MenuRow(title: "All Addresses…", detail: model.aliases.isEmpty ? nil : "\(model.aliases.count)") {
                    model.query = ""
                    model.page = .all
                }
                MenuRow(title: "Settings…") { model.page = .settings }
                    .keyboardShortcut(",")
                MenuRow(title: "Quit") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .padding(6)
        }
        .animation(Motion.standard, value: model.notice)
    }

    @ViewBuilder
    private var recent: some View {
        if model.recent.isEmpty {
            Group {
                if model.isRefreshing {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityLabel("Loading addresses")
                } else {
                    Text("No addresses yet")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
        } else {
            VStack(spacing: 1) {
                SectionTitle(text: "Recent")
                ForEach(model.recent) { alias in
                    AliasRow(alias: alias, highlighted: false)
                        .transition(.opacity)
                }
            }
            .animation(Motion.standard, value: model.recent)
        }
    }
}
