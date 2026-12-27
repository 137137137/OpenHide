import SwiftUI

struct CreatedView: View {
    @Environment(AppModel.self) private var model
    @State private var name = ""
    @FocusState private var naming: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let made = model.created {
                VStack(alignment: .leading, spacing: 4) {
                    Text(made.address)
                        .font(.title2.weight(.semibold))
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .help(made.address)
                    Text("Copied to clipboard")
                        .foregroundStyle(.secondary)
                }
                TextField("Site or app (optional)", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.large)
                    .focused($naming)
                    .onAppear { naming = true }
                HStack {
                    Spacer()
                    Button("Done", action: finish)
                        .keyboardShortcut(.defaultAction)
                }
            } else if model.isCreating {
                HStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Creating address…")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 96)
            } else {
                Text(model.notice ?? "Couldn't create an address.")
                    .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                HStack {
                    Spacer()
                    Button("Close") { Windows.shared.close("created") }
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .padding(20)
        .padding(.top, 8)
        .frame(width: 380)
        .background(Glass())
        .onExitCommand(perform: finish)
    }

    private func finish() {
        let chosen = name
        Windows.shared.close("created")
        Task {
            if chosen.trimmingCharacters(in: .whitespaces).isEmpty {
                model.dismissCreated()
            } else {
                await model.nameCreated(chosen)
            }
        }
    }
}
