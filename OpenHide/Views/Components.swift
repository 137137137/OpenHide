import SwiftUI

enum Metrics {
    static let width: CGFloat = 300
    static let inset: CGFloat = 12
    static let listHeight: CGFloat = 340
    static let corner: CGFloat = 6
}

enum Motion {
    static let standard = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.2)
    static let quick = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.15)
}

struct MenuRow: View {
    let title: String
    var detail: String?
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer(minLength: 8)
                if let detail {
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(.primary.opacity(hovering ? 0.08 : 0), in: .rect(cornerRadius: Metrics.corner))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

struct PageHeader: View {
    @Environment(AppModel.self) private var model
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Button("Done") { model.page = .list }
                .keyboardShortcut(.cancelAction)
                .controlSize(.small)
        }
        .padding(.horizontal, Metrics.inset)
        .frame(height: 44)
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 2)
    }
}

struct Banner: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.callout)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.orange.opacity(0.14), in: .rect(cornerRadius: Metrics.corner))
    }
}

struct Notice: View {
    let title: String
    var message: String?

    var body: some View {
        VStack(spacing: 8) {
            Image("MenuBarIcon")
                .resizable()
                .frame(width: 36, height: 36)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
            if let message {
                Text(message)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
