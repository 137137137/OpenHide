import Foundation
import Security

nonisolated struct StoredCookie: Codable {
    var name: String
    var value: String
    var domain: String
    var path: String
    var expires: Date?
    var secure: Bool

    init(_ cookie: HTTPCookie) {
        name = cookie.name
        value = cookie.value
        domain = cookie.domain
        path = cookie.path
        expires = cookie.expiresDate
        secure = cookie.isSecure
    }

    var cookie: HTTPCookie? {
        var fields: [HTTPCookiePropertyKey: Any] = [
            .name: name,
            .value: value,
            .domain: domain,
            .path: path,
        ]
        if let expires { fields[.expires] = expires }
        if secure { fields[.secure] = "TRUE" }
        return HTTPCookie(properties: fields)
    }
}

enum SessionVault {
    private static let service = "ideals.OpenHide.session"
    private static let account = "icloud"

    private static var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }

    static func save(_ cookies: [HTTPCookie]) {
        guard let data = try? JSONEncoder().encode(cookies.map(StoredCookie.init)) else { return }
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        guard status == errSecItemNotFound else { return }
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    static func load() -> [HTTPCookie] {
        var lookup = query
        lookup[kSecReturnData as String] = true
        lookup[kSecMatchLimit as String] = kSecMatchLimitOne
        var found: CFTypeRef?
        guard SecItemCopyMatching(lookup as CFDictionary, &found) == errSecSuccess,
              let data = found as? Data,
              let stored = try? JSONDecoder().decode([StoredCookie].self, from: data)
        else { return [] }
        let now = Date()
        return stored.filter { $0.expires.map { $0 > now } ?? true }.compactMap(\.cookie)
    }

    static func clear() {
        SecItemDelete(query as CFDictionary)
    }
}
