import SwiftUI

struct AliasRow: View {
    @Environment(AppModel.self) private var model
    let alias: Alias
    let highlighted: Bool
    @State private var hovering = false
    @State private var newLabel = ""
    @FocusState private var renaming: Bool

    private var copied: Bool { model.copiedID == alias.id }
    private var busy: Bool { model.busyIDs.contains(alias.id) }
    private var isRenaming: Bool { model.renamingID == alias.id }
    private var isConfirming: Bool { model.confirmingDeleteID == alias.id }

    var body: some View {
        Group {
            if isConfirming {
                confirmation
            } else if isRenaming {
                editor
            } else {
                row
            }
        }
        .padding(.leading, 8)
        .padding(.trailing, 4)
        .frame(minHeight: 44)
        .background(.primary.opacity(hovering || highlighted ? 0.07 : 0), in: .rect(cornerRadius: Metrics.corner))
        .onHover { hovering = $0 }
        .contextMenu { actions }
    }

    private var row: some View {
        HStack(spacing: 4) {
            Button {
                model.copy(alias)
            } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(alias.title)
                            .font(.body.weight(.medium))
                            .lineLimit(1)
                            .truncationMode(.tail)
                        if !alias.label.isEmpty {
                            Text(alias.address)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    .opacity(alias.isActive ? 1 : 0.55)
                    Spacer(minLength: 4)
                    trailing
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help(alias.label.isEmpty ? alias.address : "\(alias.label)\n\(alias.address)")
            .accessibilityLabel("\(alias.title), \(alias.address)\(alias.isActive ? "" : ", inactive")")
            .accessibilityHint("Copies the address")
            if !busy {
                Menu {
                    actions
                } label: {
                    Image(systemName: "ellipsis")
                        .accessibilityLabel("Actions for \(alias.title)")
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .frame(width: 26, height: 26)
                .opacity(hovering || highlighted ? 1 : 0)
                .accessibilityHidden(!(hovering || highlighted))
            }
        }
    }

    @ViewBuilder
    private var trailing: some View {
        if busy {
            ProgressView()
                .controlSize(.small)
                .frame(width: 26, height: 26)
        } else if copied || hovering || highlighted {
            HStack(spacing: 4) {
                if copied {
                    Text("Copied")
                        .font(.subheadline.weight(.medium))
                        .transition(.opacity)
                }
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 12, weight: .medium))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 16)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(copied ? AnyShapeStyle(.green) : AnyShapeStyle(.secondary))
            .animation(Motion.quick, value: copied)
        }
    }

    @ViewBuilder
    private var actions: some View {
        Button("Copy Address", systemImage: "doc.on.doc") { model.copy(alias) }
        Button("Rename…", systemImage: "pencil") {
            newLabel = alias.label
            model.confirmingDeleteID = nil
            model.renamingID = alias.id
        }
        Divider()
        if alias.isActive {
            Button("Deactivate", systemImage: "pause.circle") { Task { await model.setActive(false, alias) } }
        } else {
            Button("Reactivate", systemImage: "play.circle") { Task { await model.setActive(true, alias) } }
            Button("Delete…", systemImage: "trash", role: .destructive) {
                model.renamingID = nil
                model.confirmingDeleteID = alias.id
            }
        }
    }

    private var editor: some View {
        HStack(spacing: 6) {
            TextField("Label", text: $newLabel)
                .textFieldStyle(.roundedBorder)
                .focused($renaming)
                .onSubmit { Task { await model.rename(alias, to: newLabel) } }
                .onKeyPress(.escape) {
                    model.renamingID = nil
                    return .handled
                }
                .accessibilityLabel("Label for \(alias.address)")
            Button("Save") { Task { await model.rename(alias, to: newLabel) } }
                .disabled(newLabel.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .controlSize(.small)
        .padding(.trailing, 4)
        .onAppear { renaming = true }
    }

    private var confirmation: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 1) {
                Text("Delete this address?")
                    .font(.body.weight(.medium))
                Text("Mail sent to it will bounce. This can't be undone.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button("Cancel") { model.confirmingDeleteID = nil }
                .keyboardShortcut(.cancelAction)
            Button("Delete", role: .destructive) { Task { await model.delete(alias) } }
        }
        .controlSize(.small)
        .padding(.vertical, 6)
        .padding(.trailing, 4)
    }
}
