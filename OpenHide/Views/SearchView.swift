import SwiftUI

struct SearchView: View {
    @Environment(AppModel.self) private var model
    @State private var renaming: Alias?
    @State private var newName = ""
    @State private var deleting: Alias?

    private var matches: [Alias] { model.active + model.inactive }

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            List {
                if let notice = model.notice {
                    Text(notice)
                        .foregroundStyle(.orange)
                }
                ForEach(matches) { alias in
                    row(alias)
                }
            }
            .scrollContentBackground(.hidden)
            .overlay {
                if matches.isEmpty {
                    if model.trimmedQuery.isEmpty {
                        ContentUnavailableView("No Addresses", systemImage: "at")
                    } else {
                        ContentUnavailableView.search(text: model.trimmedQuery)
                    }
                }
            }
            .searchable(text: $model.query, placement: .toolbar, prompt: "Search")
            .navigationTitle("Addresses")
        }
        .background(Glass())
        .frame(minWidth: 380, idealWidth: 420, minHeight: 320, idealHeight: 520)
        .onExitCommand { Windows.shared.close("search") }
        .alert("Rename Address", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("Site or app", text: $newName)
            Button("Cancel", role: .cancel) {}
            Button("Rename") {
                if let alias = renaming {
                    Task { await model.rename(alias, to: newName) }
                }
            }
        }
        .confirmationDialog("Delete this address?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })) {
            Button("Delete", role: .destructive) {
                if let alias = deleting {
                    Task { await model.delete(alias) }
                }
            }
        } message: {
            Text("This can't be undone.")
        }
    }

    private func row(_ alias: Alias) -> some View {
        Button {
            model.copy(alias)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(alias.isUnnamed ? alias.address : alias.label)
                        .lineLimit(1)
                        .truncationMode(alias.isUnnamed ? .middle : .tail)
                    Text(alias.isUnnamed ? "Created \(alias.label)" : alias.address)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .opacity(alias.isActive ? 1 : 0.5)
                Spacer(minLength: 8)
                if model.busyIDs.contains(alias.id) {
                    ProgressView()
                        .controlSize(.small)
                } else if model.copiedID == alias.id {
                    Text("Copied")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.green)
                } else if !alias.isActive {
                    Text("Inactive")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help("Copy \(alias.address)")
        .contextMenu {
            Button("Copy Address") { model.copy(alias) }
            Button("Rename…") {
                newName = alias.isUnnamed ? "" : alias.label
                renaming = alias
            }
            Divider()
            if alias.isActive {
                Button("Deactivate") { Task { await model.setActive(false, alias) } }
            } else {
                Button("Reactivate") { Task { await model.setActive(true, alias) } }
                Button("Delete…", role: .destructive) { deleting = alias }
            }
        }
    }
}

struct Glass: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}
