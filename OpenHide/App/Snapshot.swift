#if DEBUG
import AppKit
import SwiftUI

enum Snapshot {
    static func take(model: AppModel, name: String) async {
        let arguments = ProcessInfo.processInfo.arguments
        if let query = Launch.value(after: "--query") { model.query = query }
        if arguments.contains("--dark") { NSApp.appearance = NSAppearance(named: .darkAqua) }
        try? await Task.sleep(for: .milliseconds(400))
        let root: AnyView = arguments.contains("--settings") ? AnyView(SettingsView()) : arguments.contains("--created") ? AnyView(CreatedView()) : AnyView(SearchView())

        let host = NSHostingView(rootView: root.environment(model).environment(\.controlActiveState, .key).background(Color(nsColor: .windowBackgroundColor)))
        let size = host.fittingSize
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -4000, y: -4000), size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = host
        window.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(300))
        if arguments.contains("--created") { await model.create() }
        if let query = Launch.value(after: "--query") { model.query = query }
        if arguments.contains("--copy"), let first = model.recent.first { model.copy(first) }
        try? await Task.sleep(for: .milliseconds(900))
        host.layoutSubtreeIfNeeded()
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { exit(1) }
        host.cacheDisplay(in: host.bounds, to: bitmap)
        let target = URL(fileURLWithPath: NSTemporaryDirectory()).appending(path: "\(name).png")
        try? bitmap.representation(using: .png, properties: [:])?.write(to: target)
        print("SNAPSHOT \(target.path) \(Int(size.width))x\(Int(size.height))")
        exit(0)
    }
}
#endif
