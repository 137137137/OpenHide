import AppKit
import OSLog
import WebKit

final class SignInWindow: NSObject, NSWindowDelegate, WKNavigationDelegate {
    private let log = Logger(subsystem: "ideals.OpenHide", category: "signin")
    private var window: NSWindow?
    private var web: WKWebView?
    private var onCookies: (([HTTPCookie]) -> Void)?
    private var onClose: (() -> Void)?
    private var watch: Task<Void, Never>?

    private static let trustCookie = "X-APPLE-WEBAUTH-HSA-TRUST"
    private static let check = """
        const reply = await fetch(address, { method: "POST", credentials: "include", body: "null" });
        if (!reply.ok) { return false; }
        const data = await reply.json();
        return Boolean(data.dsInfo) && data.hsaChallengeRequired !== true;
        """

    func open(seed: [HTTPCookie], onCookies: @escaping ([HTTPCookie]) -> Void, onClose: @escaping () -> Void) {
        if let window {
            NSApp.activate()
            window.makeKeyAndOrderFront(nil)
            return
        }
        self.onCookies = onCookies
        self.onClose = onClose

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
        panel.subtitle = "Use your password. Passkeys aren't supported here."
        panel.contentView = view
        panel.isReleasedWhenClosed = false
        panel.delegate = self
        panel.center()
        window = panel

        watch = Task { [weak self] in
            for cookie in seed {
                await store.setCookie(cookie)
            }
            if let home = URL(string: ICloudService.home) {
                view.load(URLRequest(url: home))
            }
            NSApp.activate()
            panel.makeKeyAndOrderFront(nil)
            await self?.waitForSession(in: view, store: store)
        }
    }

    func close() {
        window?.close()
    }

    private func waitForSession(in view: WKWebView, store: WKHTTPCookieStore) async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled else { return }
            let cookies = await store.allCookies()
            guard cookies.contains(where: { $0.name == ICloudService.sessionCookie }) else { continue }
            guard await isSignedIn(view) else { continue }
            log.notice("session ready")
            for _ in 0..<8 {
                if await store.allCookies().contains(where: { $0.name == Self.trustCookie }) { break }
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled else { return }
            }
            let final = await store.allCookies()
            let deliver = onCookies
            close()
            deliver?(final)
            return
        }
    }

    private func isSignedIn(_ view: WKWebView) async -> Bool {
        let address = "https://setup.icloud.com/setup/ws/1/validate?clientBuildNumber=2522Project44&clientMasteringNumber=2522B2"
        let result = try? await view.callAsyncJavaScript(Self.check, arguments: ["address": address], in: nil, contentWorld: .defaultClient)
        return result as? Bool == true
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        log.notice("loaded \(webView.url?.host() ?? "", privacy: .public)")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        log.error("failed to load: \(error.localizedDescription, privacy: .public)")
    }

    func windowWillClose(_ notification: Notification) {
        watch?.cancel()
        watch = nil
        web?.stopLoading()
        web = nil
        window = nil
        let done = onClose
        onCookies = nil
        onClose = nil
        done?()
    }
}
