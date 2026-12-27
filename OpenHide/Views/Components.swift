import SwiftUI

enum Metrics {
    static let width: CGFloat = 340
    static let inset: CGFloat = 12
    static let listHeight: CGFloat = 372
    static let corner: CGFloat = 7
}

enum Motion {
    static let standard = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.2)
    static let quick = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.15)
    static let press = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.12)
}

extension AnyTransition {
    static func settle(from anchor: UnitPoint, reduce: Bool) -> AnyTransition {
        reduce ? .opacity : .scale(scale: 0.97, anchor: anchor).combined(with: .opacity)
    }
}

struct IconButtonStyle: ButtonStyle {
    @State private var hovering = false
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(enabled ? .secondary : .tertiary)
            .frame(width: 26, height: 26)
            .background(.primary.opacity(configuration.isPressed ? 0.14 : hovering && enabled ? 0.08 : 0), in: .rect(cornerRadius: 6))
            .contentShape(.rect(cornerRadius: 6))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(Motion.press, value: configuration.isPressed)
            .onHover { hovering = $0 }
    }
}

struct Banner: View {
    let text: String
    let dismiss: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            Text(text)
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Dismiss", systemImage: "xmark", action: dismiss)
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .help("Dismiss")
        }
        .padding(10)
        .background(.orange.opacity(0.12), in: .rect(cornerRadius: Metrics.corner))
        .accessibilityElement(children: .combine)
    }
}

struct Notice: View {
    var symbol = "MenuBarIcon"
    let title: String
    var message: String?

    var body: some View {
        VStack(spacing: 8) {
            Image(symbol)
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
