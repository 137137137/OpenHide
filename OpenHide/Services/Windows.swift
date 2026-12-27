import AppKit
import SwiftUI

final class Windows: NSObject, NSWindowDelegate {
    static let shared = Windows()
    private var open: [String: NSWindow] = [:]

    func show(_ id: String, title: String, resizable: Bool = false, content: some View) {
        if let window = open[id] {
            NSApp.activate()
            window.makeKeyAndOrderFront(nil)
            return
        }
        let host = NSHostingController(rootView: content)
        host.sceneBridgingOptions = [.toolbars, .title]
        let window = NSWindow(contentViewController: host)
        window.identifier = NSUserInterfaceItemIdentifier(id)
        window.title = title
        window.styleMask = resizable ? [.titled, .closable, .resizable, .fullSizeContentView] : [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = !resizable
        window.isMovableByWindowBackground = true
        window.isOpaque = false
        window.backgroundColor = .clear
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        open[id] = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func close(_ id: String) {
        open[id]?.close()
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, let id = window.identifier?.rawValue else { return }
        open[id] = nil
    }
}
