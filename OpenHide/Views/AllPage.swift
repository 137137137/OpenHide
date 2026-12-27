import SwiftUI

struct AllPage: View {
    @Environment(AppModel.self) private var model
    @FocusState private var searching: Bool
    @State private var highlighted: String?

    private var visible: [Alias] { model.active + model.inactive }

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            PageHeader(title: "All Addresses")
            TextField("Search", text: $model.query)
                .textFieldStyle(.roundedBorder)
                .focused($searching)
                .onKeyPress(.downArrow) { move(1) }
                .onKeyPress(.upArrow) { move(-1) }
                .onSubmit(submit)
                .padding(.horizontal, Metrics.inset)
                .padding(.bottom, 10)
            if let notice = model.notice {
                Banner(text: notice)
                    .padding(.horizontal, Metrics.inset)
                    .padding(.bottom, 8)
                    .transition(.opacity)
            }
            Divider()
            results
        }
        .animation(Motion.standard, value: model.notice)
        .onAppear { searching = true }
        .onChange(of: model.query) { highlighted = nil }
    }

    @ViewBuilder
    private var results: some View {
        if visible.isEmpty {
            VStack(spacing: 10) {
                Text(model.aliases.isEmpty ? "No addresses yet" : "No matches")
                    .foregroundStyle(.secondary)
                if !model.trimmedQuery.isEmpty {
                    Button {
                        model.beginDraft(label: model.trimmedQuery)
                    } label: {
                        Text("Create “\(model.trimmedQuery)”")
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .frame(height: 110)
        } else {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(model.active) { alias in
                            AliasRow(alias: alias, highlighted: highlighted == alias.id)
                                .id(alias.id)
                        }
                        if !model.inactive.isEmpty {
                            SectionTitle(text: "Inactive")
                            ForEach(model.inactive) { alias in
                                AliasRow(alias: alias, highlighted: highlighted == alias.id)
                                    .id(alias.id)
                            }
                        }
                    }
                    .padding(6)
                }
                .frame(maxHeight: Metrics.listHeight)
                .fixedSize(horizontal: false, vertical: true)
                .onChange(of: highlighted) { _, target in
                    if let target { proxy.scrollTo(target) }
                }
            }
        }
    }

    private func move(_ step: Int) -> KeyPress.Result {
        let list = visible
        guard !list.isEmpty else { return .ignored }
        let current = highlighted.flatMap { id in list.firstIndex { $0.id == id } }
        let next = current.map { min(max($0 + step, 0), list.count - 1) } ?? (step > 0 ? 0 : list.count - 1)
        highlighted = list[next].id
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
