import Foundation
import OSLog

final class ICloudService: AliasService {
    static let home = "https://www.icloud.com"
    static let userAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15"
    static let sessionCookie = "X-APPLE-WEBAUTH-TOKEN"

    private let log = Logger(subsystem: "ideals.OpenHide", category: "icloud")
    private let clientID = UUID().uuidString.lowercased()
    private let jar: HTTPCookieStorage
    private let session: URLSession
    private var mailBase: URL?
    private var dsid: String?

    init() {
        let setup = URLSessionConfiguration.ephemeral
        setup.httpAdditionalHeaders = ["User-Agent": Self.userAgent]
        setup.timeoutIntervalForRequest = 20
        setup.waitsForConnectivity = false
        jar = setup.httpCookieStorage ?? HTTPCookieStorage()
        session = URLSession(configuration: setup)
        SessionVault.load().forEach(jar.setCookie)
    }

    var hasSavedSession: Bool {
        (jar.cookies ?? []).contains { $0.name == Self.sessionCookie }
    }

    var seedCookies: [HTTPCookie] {
        (jar.cookies ?? []).filter { !$0.name.hasPrefix("X-APPLE-WEBAUTH") }
    }

    func restore() async throws -> Account {
        guard hasSavedSession else { throw ServiceError.signedOut }
        return try await validate()
    }

    func adopt(_ cookies: [HTTPCookie]) async throws -> Account {
        (jar.cookies ?? []).forEach(jar.deleteCookie)
        cookies.forEach(jar.setCookie)
        return try await validate()
    }

    func signOut() {
        (jar.cookies ?? []).forEach(jar.deleteCookie)
        SessionVault.clear()
        mailBase = nil
        dsid = nil
    }

    func list() async throws -> [Alias] {
        struct Page: Decodable { let hmeEmails: [Alias] }
        let page: Page = try await mail("v2/hme/list", body: nil)
        return page.hmeEmails
    }

    func generate() async throws -> String {
        struct Fresh: Decodable { let hme: String }
        let fresh: Fresh = try await mail("v1/hme/generate", body: ["langCode": "en-us"])
        return fresh.hme
    }

    func reserve(address: String, label: String, note: String) async throws -> Alias {
        struct Reserved: Decodable { let hme: Alias }
        let reserved: Reserved = try await mail("v1/hme/reserve", body: ["hme": address, "label": label, "note": note])
        return reserved.hme
    }

    func setActive(_ active: Bool, id: String) async throws {
        let _: Ignored = try await mail(active ? "v1/hme/reactivate" : "v1/hme/deactivate", body: ["anonymousId": id])
    }

    func delete(id: String) async throws {
        let _: Ignored = try await mail("v1/hme/delete", body: ["anonymousId": id])
    }

    func rename(id: String, label: String, note: String) async throws {
        let _: Ignored = try await mail("v1/hme/updateMetaData", body: ["anonymousId": id, "label": label, "note": note])
    }

    private struct Ignored: Decodable {
        init(from decoder: any Decoder) throws {}
    }

    private struct Envelope<Payload: Decodable>: Decodable {
        let success: Bool?
        let result: Payload?
        let error: Failure?
        let reason: String?
    }

    private struct Failure: Decodable {
        let errorMessage: String?
    }

    private struct Validation: Decodable {
        struct Info: Decodable {
            let dsid: String?
            let fullName: String?
            let appleId: String?
            let primaryEmail: String?
            let isHideMyEmailFeatureAvailable: Bool?
        }
        struct Endpoint: Decodable {
            let url: String?
        }
        let dsInfo: Info?
        let webservices: [String: Endpoint]?
    }

    private func validate() async throws -> Account {
        var request = try request("https://setup.icloud.com/setup/ws/1/validate")
        request.httpMethod = "POST"
        request.httpBody = Data("null".utf8)
        let (data, status) = try await send(request)
        guard status == 200 else {
            if isWebAccessOff(data) { throw ServiceError.unavailable(.webAccessOff) }
            if [401, 403, 421, 450].contains(status) { throw ServiceError.signedOut }
            throw ServiceError.server("iCloud didn't respond as expected (\(status)).")
        }
        guard let reply = try? JSONDecoder().decode(Validation.self, from: data), let info = reply.dsInfo else {
            throw ServiceError.server("iCloud sent a reply OpenHide couldn't read.")
        }
        persist()
        dsid = info.dsid
        let account = Account(name: info.fullName ?? "", appleID: info.appleId ?? info.primaryEmail ?? "")
        guard info.isHideMyEmailFeatureAvailable != false,
              let base = reply.webservices?["premiummailsettings"]?.url.flatMap(URL.init(string:))
        else {
            mailBase = nil
            throw ServiceError.unavailable(.needsICloudPlus)
        }
        mailBase = base
        return account
    }

    private func mail<Payload: Decodable>(_ path: String, body: [String: String]?, retried: Bool = false) async throws -> Payload {
        if mailBase == nil { _ = try await restore() }
        guard let mailBase else { throw ServiceError.signedOut }
        var request = try request(mailBase.appending(path: path).absoluteString)
        if let body {
            request.httpMethod = "POST"
            request.httpBody = try JSONEncoder().encode(body)
        }
        let (data, status) = try await send(request)
        if [401, 421, 450].contains(status) {
            if isWebAccessOff(data) { throw ServiceError.unavailable(.webAccessOff) }
            guard !retried else { throw ServiceError.signedOut }
            _ = try await validate()
            return try await mail(path, body: body, retried: true)
        }
        let envelope = try? JSONDecoder().decode(Envelope<Payload>.self, from: data)
        guard (200..<300).contains(status), envelope?.success != false, let result = envelope?.result else {
            let reason = envelope?.error?.errorMessage ?? envelope?.reason
            throw ServiceError.server(reason ?? "iCloud couldn't complete that (\(status)).")
        }
        persist()
        return result
    }

    private func request(_ address: String) throws -> URLRequest {
        guard var parts = URLComponents(string: address) else { throw ServiceError.server("Bad address.") }
        var items = [
            URLQueryItem(name: "clientBuildNumber", value: "2522Project44"),
            URLQueryItem(name: "clientMasteringNumber", value: "2522B2"),
            URLQueryItem(name: "clientId", value: clientID),
        ]
        if let dsid { items.append(URLQueryItem(name: "dsid", value: dsid)) }
        parts.queryItems = items
        guard let url = parts.url else { throw ServiceError.server("Bad address.") }
        var request = URLRequest(url: url)
        request.setValue(Self.home, forHTTPHeaderField: "Origin")
        request.setValue(Self.home + "/", forHTTPHeaderField: "Referer")
        request.setValue("text/plain;charset=UTF-8", forHTTPHeaderField: "Content-Type")
        request.setValue("*/*", forHTTPHeaderField: "Accept")
        return request
    }

    private func send(_ request: URLRequest) async throws -> (Data, Int) {
        do {
            let (data, response) = try await session.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            log.info("\(request.httpMethod ?? "GET", privacy: .public) \(request.url?.path ?? "", privacy: .public) \(status)")
            return (data, status)
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch is URLError {
            throw ServiceError.offline
        }
    }

    private func isWebAccessOff(_ data: Data) -> Bool {
        String(decoding: data, as: UTF8.self).localizedCaseInsensitiveContains("global session")
    }

    private func persist() {
        SessionVault.save(jar.cookies ?? [])
    }
}
