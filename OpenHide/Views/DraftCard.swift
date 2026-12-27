import SwiftUI

struct DraftCard: View {
    @Environment(AppModel.self) private var model
    @FocusState private var labelFocused: Bool

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("New address")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Group {
                        if let address = model.draft?.address {
                            Text(address)
                                .textSelection(.enabled)
                                .help(address)
                        } else {
                            Text("Generating…")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                    .truncationMode(.middle)
                }
                Spacer(minLength: 4)
                if model.draft?.isGenerating == true {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 26, height: 26)
                } else {
                    Button("Generate Another", systemImage: "arrow.triangle.2.circlepath") {
                        Task { await model.shuffle() }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(IconButtonStyle())
                    .disabled(model.draft?.isSaving == true)
                    .help("Generate a different address")
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Label")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("What is it for?", text: Binding(get: { model.draft?.label ?? "" }, set: { model.draft?.label = $0 }))
                    .textFieldStyle(.roundedBorder)
                    .focused($labelFocused)
                    .onSubmit { Task { await model.saveDraft() } }
                    .accessibilityLabel("Label")
            }
            HStack {
                Spacer()
                Button("Cancel") {
                    withAnimation(Motion.standard) { model.cancelDraft() }
                }
                    .keyboardShortcut(.cancelAction)
                Button(model.draft?.isSaving == true ? "Creating…" : "Create and Copy") {
                    Task { await model.saveDraft() }
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(!model.canSaveDraft)
            }
        }
        .padding(10)
        .background(.primary.opacity(0.05), in: .rect(cornerRadius: 9))
        .onAppear { labelFocused = true }
    }
}
