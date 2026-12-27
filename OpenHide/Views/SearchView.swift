import SwiftUI

struct SearchView: View {
    @Environment(AppModel.self) private var model
    @State private var highlighted: String?
    @State private var shown = false

    private var matches: [Alias] { model.active + model.inactive }

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            SearchField(text: $model.query, focused: shown, onMove: move, onSubmit: submit)
                .padding(.horizontal, 12)
                .padding(.top, 28)
                .padding(.bottom, 10)
            if let notice = model.notice {
                Banner(text: notice)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
            }
            Divider()
            if matches.isEmpty {
                Text(model.aliases.isEmpty ? "No Addresses" : "No Results")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 1) {
                            ForEach(matches) { alias in
                                AliasRow(alias: alias, highlighted: highlighted == alias.id)
                                    .id(alias.id)
                            }
                        }
                        .padding(6)
                    }
                    .onChange(of: highlighted) { _, target in
                        if let target { proxy.scrollTo(target) }
                    }
                }
            }
        }
        .frame(width: 380, height: 460)
        .onAppear { shown = true }
        .onChange(of: model.query) { highlighted = nil }
        .onExitCommand { Windows.shared.close("search") }
    }

    private func move(_ step: Int) {
        let list = matches
        guard !list.isEmpty else { return }
        let current = highlighted.flatMap { id in list.firstIndex { $0.id == id } }
        let next = current.map { min(max($0 + step, 0), list.count - 1) } ?? (step > 0 ? 0 : list.count - 1)
        highlighted = list[next].id
    }

    private func submit() {
        if let pick = matches.first(where: { $0.id == highlighted }) {
            model.copy(pick)
        }
    }
}
