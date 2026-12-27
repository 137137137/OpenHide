import Foundation

protocol AliasService: AnyObject {
    var hasSavedSession: Bool { get }
    var seedCookies: [HTTPCookie] { get }
    func restore() async throws -> Account
    func adopt(_ cookies: [HTTPCookie]) async throws -> Account
    func list() async throws -> [Alias]
    func generate() async throws -> String
    func reserve(address: String, label: String, note: String) async throws -> Alias
    func setActive(_ active: Bool, id: String) async throws
    func delete(id: String) async throws
    func rename(id: String, label: String, note: String) async throws
    func signOut()
}
