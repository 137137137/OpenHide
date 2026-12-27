import AppKit
import Observation
import SwiftUI

@Observable
final class AppModel {
    enum Phase: Equatable {
        case launching
        case signedOut(expired: Bool)
        case unavailable(Unavailable)
        case ready
    }

    struct Draft: Equatable {
        var address: String?
        var label = ""
        var isGenerating = false
        var isSaving = false
    }

    enum Page {
        case list, all
    }

    private(set) var phase: Phase = .launching
    private(set) var account: Account?
    private(set) var aliases: [Alias] = []
    private(set) var isRefreshing = false
    private(set) var isSigningIn = false
    private(set) var lastUpdated: Date?
    private(set) var copiedID: String?
    private(set) var busyIDs: Set<String> = []
    private(set) var notice: String?
    var query = ""
    var draft: Draft?
    var page: Page = .list
    var renamingID: String?
    var confirmingDeleteID: String?
    var launchAtLogin = LoginItem.isEnabled

    private let service: any AliasService
    private let signIn = SignInWindow()
    private var copyReset: Task<Void, Never>?
    private var noticeReset: Task<Void, Never>?
    private var keepAlive: Task<Void, Never>?

    init(service: any AliasService) {
        self.service = service
    }

    var active: [Alias] {
        aliases.filter { $0.isActive && $0.matches(query) }
    }

    var inactive: [Alias] {
        aliases.filter { !$0.isActive && $0.matches(query) }
    }

    var recent: [Alias] {
        Array(aliases.filter(\.isActive).prefix(5))
    }

    var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespaces)
    }

    func start() async {
        guard phase == .launching else { return }
        await restore()
        keepAlive = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(6 * 3600))
                await self?.refresh(silently: true)
            }
        }
    }

    func panelOpened() {
        if draft == nil {
            page = .list
            query = ""
        }
        guard phase == .ready else { return }
        let stale = lastUpdated.map { Date().timeIntervalSince($0) > 60 } ?? true
        if stale { Task { await refresh(silently: true) } }
    }

    func refresh(silently: Bool = false) async {
        guard phase == .ready, !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            aliases = sorted(try await service.list())
            lastUpdated = .now
        } catch {
            handle(error, quiet: silently)
        }
    }

    func beginSignIn() {
        isSigningIn = true
        signIn.open(seed: service.seedCookies) { [weak self] cookies in
            Task { await self?.finishSignIn(cookies) }
        } onClose: { [weak self] in
            self?.isSigningIn = false
        }
    }

    func signOut() {
        service.signOut()
        account = nil
        aliases = []
        draft = nil
        lastUpdated = nil
        page = .list
        phase = .signedOut(expired: false)
    }

    func beginDraft(label: String = "") {
        guard phase == .ready else { return }
        page = .list
        query = ""
        if draft == nil {
            draft = Draft(label: label)
        } else if !label.isEmpty {
            draft?.label = label
        }
        if draft?.address == nil { Task { await shuffle() } }
    }

    func cancelDraft() {
        draft = nil
    }

    func shuffle() async {
        guard draft != nil, draft?.isGenerating == false else { return }
        draft?.isGenerating = true
        do {
            let address = try await service.generate()
            draft?.address = address
        } catch {
            handle(error)
        }
        draft?.isGenerating = false
    }

    var canSaveDraft: Bool {
        guard let draft else { return false }
        return draft.address != nil && !draft.isSaving && !draft.isGenerating && !draft.label.trimmingCharacters(in: .whitespaces).isEmpty
    }

    func saveDraft() async {
        guard canSaveDraft, let pending = draft, let address = pending.address else { return }
        draft?.isSaving = true
        do {
            let created = try await service.reserve(address: address, label: pending.label.trimmingCharacters(in: .whitespaces), note: "")
            withAnimation(Motion.standard) {
                aliases.insert(created, at: 0)
                draft = nil
                query = ""
            }
            copy(created)
        } catch {
            draft?.isSaving = false
            handle(error)
        }
    }

    func copy(_ alias: Alias) {
        let board = NSPasteboard.general
        board.clearContents()
        board.setString(alias.address, forType: .string)
        copiedID = alias.id
        copyReset?.cancel()
        copyReset = Task {
            try? await Task.sleep(for: .seconds(1.4))
            guard !Task.isCancelled else { return }
            copiedID = nil
        }
    }

    func setActive(_ active: Bool, _ alias: Alias) async {
        await mutate(alias) {
            try await self.service.setActive(active, id: alias.id)
            self.update(alias.id) { $0.isActive = active }
        }
    }

    func rename(_ alias: Alias, to label: String) async {
        let clean = label.trimmingCharacters(in: .whitespaces)
        renamingID = nil
        guard !clean.isEmpty, clean != alias.label else { return }
        await mutate(alias) {
            try await self.service.rename(id: alias.id, label: clean, note: alias.note)
            self.update(alias.id) { $0.label = clean }
        }
    }

    func delete(_ alias: Alias) async {
        confirmingDeleteID = nil
        await mutate(alias) {
            try await self.service.delete(id: alias.id)
            self.aliases.removeAll { $0.id == alias.id }
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try LoginItem.set(enabled)
        } catch {
            show("Move OpenHide to Applications first.")
        }
        launchAtLogin = LoginItem.isEnabled
    }

    func openSystemSettings() {
        let link = "x-apple.systempreferences:com.apple.systempreferences.AppleIDSettings?email/prefs/storage?root=APPLE_ACCOUNT&path=ICLOUD_SERVICE/PRIVATE_EMAIL_MANAGE"
        if let url = URL(string: link) { NSWorkspace.shared.open(url) }
    }

    func dismissNotice() {
        notice = nil
    }

    private func restore() async {
        guard service.hasSavedSession else {
            phase = .signedOut(expired: false)
            return
        }
        do {
            account = try await service.restore()
            phase = .ready
            await refresh()
        } catch ServiceError.offline {
            phase = .ready
            show(ServiceError.offline.message)
        } catch {
            handle(error)
        }
    }

    private func finishSignIn(_ cookies: [HTTPCookie]) async {
        do {
            account = try await service.adopt(cookies)
            phase = .ready
            await refresh()
        } catch {
            handle(error)
        }
    }

    private func mutate(_ alias: Alias, _ work: @escaping () async throws -> Void) async {
        guard !busyIDs.contains(alias.id) else { return }
        busyIDs.insert(alias.id)
        defer { busyIDs.remove(alias.id) }
        do {
            try await work()
        } catch {
            handle(error)
        }
    }

    private func update(_ id: String, _ change: (inout Alias) -> Void) {
        guard let index = aliases.firstIndex(where: { $0.id == id }) else { return }
        change(&aliases[index])
    }

    private func sorted(_ list: [Alias]) -> [Alias] {
        list.sorted { ($0.created ?? .distantPast) > ($1.created ?? .distantPast) }
    }

    private func handle(_ error: any Error, quiet: Bool = false) {
        if error is CancellationError { return }
        guard let failure = error as? ServiceError else {
            if !quiet { show("Something went wrong.") }
            return
        }
        switch failure {
        case .signedOut:
            draft = nil
            phase = .signedOut(expired: account != nil || service.hasSavedSession)
        case .unavailable(let reason):
            draft = nil
            phase = .unavailable(reason)
        case .offline, .server:
            if !quiet { show(failure.message) }
        }
    }

    private func show(_ text: String) {
        notice = text
        noticeReset?.cancel()
        noticeReset = Task {
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            notice = nil
        }
    }
}
