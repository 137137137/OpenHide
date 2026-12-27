import AppKit
import OSLog
import WebKit

final class SignInWindow: NSObject, NSWindowDelegate, WKHTTPCookieStoreObserver, WKNavigationDelegate {
    private let log = Logger(subsystem: "ideals.OpenHide", category: "signin")
    private var window: NSWindow?
    private var web: WKWebView?
    private var onCookies: (([HTTPCookie]) -> Void)?
    private var onClose: (() -> Void)?
    private var lastToken: String?
    private var settle: Task<Void, Never>?

    var isOpen: Bool { window != nil }

    func open(seed: [HTTPCookie], onCookies: @escaping ([HTTPCookie]) -> Void, onClose: @escaping () -> Void) {
        if let window {
            NSApp.activate()
            window.makeKeyAndOrderFront(nil)
            return
        }
        self.onCookies = onCookies
        self.onClose = onClose
        lastToken = nil

        let setup = WKWebViewConfiguration()
        setup.websiteDataStore = .nonPersistent()
        let store = setup.websiteDataStore.httpCookieStore
        let view = WKWebView(frame: .zero, configuration: setup)
        view.customUserAgent = ICloudService.userAgent
        view.navigationDelegate = self
        web = view

        let panel = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 680),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        panel.title = "Sign In to iCloud"
        panel.contentView = view
        panel.isReleasedWhenClosed = false
        panel.delegate = self
        panel.center()
        window = panel

        Task {
            for cookie in seed {
                await store.setCookie(cookie)
            }
            store.add(self)
            if let home = URL(string: ICloudService.home) {
                view.load(URLRequest(url: home))
            }
            NSApp.activate()
            panel.makeKeyAndOrderFront(nil)
        }
    }

    func close() {
        window?.close()
    }

    nonisolated func cookiesDidChange(in cookieStore: WKHTTPCookieStore) {
        Task { @MainActor in
            let cookies = await cookieStore.allCookies()
            guard let token = cookies.first(where: { $0.name == ICloudService.sessionCookie })?.value, token != lastToken else { return }
            lastToken = token
            settle?.cancel()
            settle = Task {
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled else { return }
                onCookies?(await cookieStore.allCookies())
            }
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        log.notice("loaded \(webView.url?.host() ?? "", privacy: .public)")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        log.error("failed to load: \(error.localizedDescription, privacy: .public)")
    }

    func retry() {
        lastToken = nil
    }

    func windowWillClose(_ notification: Notification) {
        settle?.cancel()
        web?.configuration.websiteDataStore.httpCookieStore.remove(self)
        web?.stopLoading()
        web = nil
        window = nil
        let done = onClose
        onCookies = nil
        onClose = nil
        done?()
    }
}
