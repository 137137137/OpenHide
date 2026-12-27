import SwiftUI

struct DraftCard: View {
    @Environment(AppModel.self) private var model
    @FocusState private var labelFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Site or app", text: Binding(get: { model.draft?.label ?? "" }, set: { model.draft?.label = $0 }))
                .textFieldStyle(.roundedBorder)
                .controlSize(.large)
                .focused($labelFocused)
                .onSubmit { Task { await model.saveDraft() } }
            Text(model.draft?.address ?? "Getting an address…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
                .help(model.draft?.address ?? "")
                .padding(.horizontal, 2)
            HStack(spacing: 8) {
                Button {
                    withAnimation(Motion.standard) { model.cancelDraft() }
                } label: {
                    Text("Cancel")
                        .frame(maxWidth: .infinity)
                }
                .keyboardShortcut(.cancelAction)
                Button {
                    Task { await model.saveDraft() }
                } label: {
                    Text(model.draft?.isSaving == true ? "Creating…" : "Create")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(!model.canSaveDraft)
            }
            .controlSize(.large)
        }
        .onAppear { labelFocused = true }
    }
}
