import SwiftUI

struct ListPage: View {
    @Environment(AppModel.self) private var model
    @FocusState private var searching: Bool
    @State private var highlighted: String?
    @State private var showInactive = false
    @State private var spin = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var visible: [Alias] {
        model.active + (showInactive || !model.trimmedQuery.isEmpty ? model.inactive : [])
    }

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            header(query: $model.query)
            if let notice = model.notice {
                Banner(text: notice, dismiss: model.dismissNotice)
                    .padding(.horizontal, Metrics.inset)
                    .padding(.bottom, 8)
                    .transition(.opacity)
            }
            if model.draft != nil {
                DraftCard()
                    .padding(.horizontal, Metrics.inset)
                    .padding(.bottom, 8)
                    .transition(.settle(from: .topTrailing, reduce: reduceMotion))
            }
            Divider()
            results
            Divider()
            footer
        }
        .animation(Motion.standard, value: model.notice)
        .onAppear { searching = model.draft == nil }
        .onChange(of: model.query) { highlighted = nil }
        .onChange(of: model.draft == nil) { _, closed in
            if closed { searching = true }
        }
        .background {
            Button("New Address") { model.beginDraft(label: model.trimmedQuery) }
                .keyboardShortcut("n")
                .hidden()
            Button("Refresh") { Task { await model.refresh() } }
                .keyboardShortcut("r")
                .hidden()
            Button("Settings…") { model.page = .settings }
                .keyboardShortcut(",")
                .hidden()
        }
    }

    private func header(query: Binding<String>) -> some View {
        HStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField("Search addresses", text: query)
                    .textFieldStyle(.plain)
                    .focused($searching)
                    .onKeyPress(.downArrow) { move(1) }
                    .onKeyPress(.upArrow) { move(-1) }
                    .onKeyPress(.escape) { clear() }
                    .onSubmit(submit)
                if !query.wrappedValue.isEmpty {
                    Button("Clear Search", systemImage: "xmark.circle.fill") { query.wrappedValue = "" }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.plain)
                        .foregroundStyle(.tertiary)
                        .help("Clear search")
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 28)
            .background(.primary.opacity(0.06), in: .rect(cornerRadius: Metrics.corner))
            Button("New Address", systemImage: "plus") {
                withAnimation(Motion.standard) { model.beginDraft(label: model.trimmedQuery) }
            }
                .labelStyle(.iconOnly)
                .buttonStyle(IconButtonStyle())
                .disabled(model.draft != nil)
                .help("Create a new address (⌘N)")
        }
        .padding(Metrics.inset)
    }

    @ViewBuilder
    private var results: some View {
        if model.aliases.isEmpty && model.isRefreshing {
            ProgressView()
                .controlSize(.small)
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .accessibilityLabel("Loading addresses")
        } else if model.aliases.isEmpty {
            empty(title: "No addresses yet", message: "Create one and it's copied, ready to paste.", action: "Create an Address")
        } else if visible.isEmpty && model.inactive.isEmpty {
            empty(title: "No matches", message: "Nothing matches “\(model.trimmedQuery)”.", action: "Create “\(model.trimmedQuery)”")
        } else {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(model.active) { alias in
                            AliasRow(alias: alias, highlighted: highlighted == alias.id)
                                .id(alias.id)
                                .transition(.opacity)
                        }
                        if !model.inactive.isEmpty {
                            inactiveHeader
                            if showInactive || !model.trimmedQuery.isEmpty {
                                ForEach(model.inactive) { alias in
                                    AliasRow(alias: alias, highlighted: highlighted == alias.id)
                                        .id(alias.id)
                                        .transition(.opacity)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 6)
                    .animation(Motion.standard, value: model.aliases)
                }
                .frame(maxHeight: model.draft == nil ? Metrics.listHeight : Metrics.listHeight - 140)
                .fixedSize(horizontal: false, vertical: true)
                .onChange(of: highlighted) { _, target in
                    if let target { proxy.scrollTo(target) }
                }
            }
        }
    }

    private var inactiveHeader: some View {
        Button {
            withAnimation(Motion.standard) { showInactive.toggle() }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .rotationEffect(.degrees(showInactive || !model.trimmedQuery.isEmpty ? 90 : 0))
                Text("Inactive")
                Text("\(model.inactive.count)")
                    .monospacedDigit()
                Spacer()
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8)
            .padding(.top, 10)
            .padding(.bottom, 4)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!model.trimmedQuery.isEmpty)
        .accessibilityLabel("Inactive addresses, \(model.inactive.count)")
        .accessibilityValue(showInactive ? "Expanded" : "Collapsed")
    }

    private func empty(title: String, message: String, action: String) -> some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
            if model.draft == nil {
                Button {
                    withAnimation(Motion.standard) { model.beginDraft(label: model.trimmedQuery) }
                } label: {
                    Text(action)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .frame(height: 140)
    }

    private var footer: some View {
        HStack(spacing: 2) {
            Text(status)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(1)
            Spacer(minLength: 8)
            Button {
                Task { await model.refresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .rotationEffect(.degrees(spin))
                    .accessibilityLabel("Refresh")
            }
                .buttonStyle(IconButtonStyle())
                .disabled(model.isRefreshing)
                .help("Refresh (⌘R)")
                .onChange(of: model.isRefreshing) { _, refreshing in
                    guard refreshing, !reduceMotion else { return }
                    withAnimation(.linear(duration: 0.6)) { spin += 360 }
                }
            Menu {
                Button("Settings…") { model.page = .settings }
                Button("Manage in System Settings…", action: model.openSystemSettings)
                Divider()
                Button("Quit OpenHide") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            } label: {
                Image(systemName: "ellipsis.circle")
                    .accessibilityLabel("More")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .frame(width: 26, height: 26)
            .help("Settings and more")
        }
        .padding(.leading, Metrics.inset)
        .padding(.trailing, 8)
        .frame(height: 38)
    }

    private var status: String {
        if model.isRefreshing && !model.aliases.isEmpty { return "Updating…" }
        let count = model.aliases.count(where: \.isActive)
        return count == 1 ? "1 active address" : "\(count) active addresses"
    }

    private func move(_ step: Int) -> KeyPress.Result {
        let list = visible
        guard !list.isEmpty else { return .ignored }
        let current = highlighted.flatMap { id in list.firstIndex { $0.id == id } }
        let next = current.map { min(max($0 + step, 0), list.count - 1) } ?? (step > 0 ? 0 : list.count - 1)
        highlighted = list[next].id
        return .handled
    }

    private func clear() -> KeyPress.Result {
        guard !model.query.isEmpty else { return .ignored }
        model.query = ""
        return .handled
    }

    private func submit() {
        let list = visible
        if let pick = list.first(where: { $0.id == highlighted }) ?? (model.trimmedQuery.isEmpty ? nil : list.first) {
            model.copy(pick)
        } else if !model.trimmedQuery.isEmpty {
            model.beginDraft(label: model.trimmedQuery)
        }
    }
}
