import SwiftUI

struct HomePage: View {
    @Environment(AppModel.self) private var model
    @State private var highlighted: String?
    @State private var shown = false

    private var searching: Bool { !model.trimmedQuery.isEmpty }
    private var matches: [Alias] { model.active + model.inactive }

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                if let notice = model.notice {
                    Banner(text: notice)
                        .transition(.opacity)
                }
                Button {
                    Task { await model.create() }
                } label: {
                    Text("Create New Address")
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut("n")
                .disabled(model.isCreating)
                if model.isCreating {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Creating…")
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(10)
                    .background(.quaternary, in: .rect(cornerRadius: Metrics.corner))
                    .transition(.opacity)
                } else if let made = model.created {
                    CreatedCard(alias: made)
                        .transition(.opacity)
                }
            }
            .padding(Metrics.inset)
            Divider()
                .padding(.horizontal, Metrics.inset)
            SearchField(text: $model.query, focused: shown && model.created == nil, onMove: move, onSubmit: submit)
                .padding(Metrics.inset)
            list
            Divider()
                .padding(.horizontal, Metrics.inset)
            SettingsRow()
                .padding(6)
        }
        .animation(Motion.standard, value: model.notice)
        .animation(Motion.standard, value: model.isCreating)
        .onAppear { shown = true }
        .onDisappear { shown = false }
        .onChange(of: model.query) { highlighted = nil }
    }

    @ViewBuilder
    private var list: some View {
        if searching {
            if matches.isEmpty {
                VStack(spacing: 8) {
                    Text("No Results")
                        .foregroundStyle(.secondary)
                    Button {
                        let name = model.trimmedQuery
                        Task { await model.create(named: name) }
                    } label: {
                        Text("Create “\(model.trimmedQuery)”")
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 1) {
                            ForEach(matches) { alias in
                                AliasRow(alias: alias, highlighted: (highlighted ?? matches.first?.id) == alias.id)
                                    .id(alias.id)
                            }
                        }
                        .padding(.horizontal, 6)
                        .padding(.bottom, 6)
                    }
                    .frame(maxHeight: Metrics.listHeight)
                    .fixedSize(horizontal: false, vertical: true)
                    .onChange(of: highlighted) { _, target in
                        if let target { proxy.scrollTo(target) }
                    }
                }
            }
        } else if model.recent.isEmpty {
            if model.isRefreshing && model.aliases.isEmpty {
                ProgressView()
                    .controlSize(.small)
                    .padding(.bottom, 14)
                    .accessibilityLabel("Loading addresses")
            }
        } else {
            VStack(spacing: 1) {
                Text("Recently Created")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 6)
                    .padding(.bottom, 2)
                ForEach(model.recent) { alias in
                    AliasRow(alias: alias, highlighted: highlighted == alias.id)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 6)
        }
    }

    private func move(_ step: Int) {
        let list = searching ? matches : model.recent
        guard !list.isEmpty else { return }
        let current = highlighted.flatMap { id in list.firstIndex { $0.id == id } }
        let next = current.map { min(max($0 + step, 0), list.count - 1) } ?? (step > 0 ? 0 : list.count - 1)
        highlighted = list[next].id
    }

    private func submit() {
        let list = searching ? matches : model.recent
        if let pick = list.first(where: { $0.id == highlighted }) ?? (searching ? list.first : nil) {
            model.copy(pick)
        }
    }
}

struct CreatedCard: View {
    @Environment(AppModel.self) private var model
    let alias: Alias
    @State private var name = ""
    @FocusState private var naming: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(alias.address)
                    .font(.title3.weight(.semibold))
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(alias.address)
                Text("Copied")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            TextField("Site or app (optional)", text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($naming)
                .onSubmit { Task { await model.nameCreated(name) } }
                .onKeyPress(.escape) {
                    model.dismissCreated()
                    return .handled
                }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary, in: .rect(cornerRadius: Metrics.corner))
        .onAppear { naming = true }
    }
}
