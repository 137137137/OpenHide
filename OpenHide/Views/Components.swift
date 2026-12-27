import SwiftUI

enum Metrics {
    static let corner: CGFloat = 8
}

enum Motion {
    static let standard = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.2)
    static let quick = Animation.timingCurve(0.23, 1, 0.32, 1, duration: 0.15)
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
