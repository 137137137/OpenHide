#if DEBUG
import Foundation

final class DemoService: AliasService {
    enum Shape: String {
        case normal, worst, empty, signedOut, unavailable
    }

    private let shape: Shape
    private var aliases: [Alias]
    private var counter = 0

    init(shape: Shape) {
        self.shape = shape
        switch shape {
        case .normal:
            aliases = Self.normal
        case .worst:
            aliases = Self.worst
        case .empty, .signedOut, .unavailable:
            aliases = []
        }
    }

    var hasSavedSession: Bool { shape != .signedOut }
    var seedCookies: [HTTPCookie] { [] }

    func restore() async throws -> Account {
        switch shape {
        case .signedOut: throw ServiceError.signedOut
        case .unavailable: throw ServiceError.unavailable(.needsICloudPlus)
        case .worst: return Account(name: "Wolfeschlegelsteinhausenbergerdorff Maximilian-Alexander von Hohenzollern-Sigmaringen", appleID: "an.extraordinarily.long.apple.account.address.that.never.ends@subdomain.example-company.co.uk")
        default: return Account(name: "Alex Morgan", appleID: "alex@example.com")
        }
    }

    func adopt(_ cookies: [HTTPCookie]) async throws -> Account {
        try await restore()
    }

    func list() async throws -> [Alias] {
        aliases
    }

    func generate() async throws -> String {
        counter += 1
        let words = ["amber", "quiet", "harbor", "maple", "cobalt", "drift"]
        return "\(words[counter % words.count])-\(words[(counter + 2) % words.count]).\(counter)\(counter + 3)@icloud.com"
    }

    func reserve(address: String, label: String, note: String) async throws -> Alias {
        let alias = Alias(id: UUID().uuidString, address: address, label: label, note: note, created: .now)
        aliases.insert(alias, at: 0)
        return alias
    }

    func setActive(_ active: Bool, id: String) async throws {
        guard let index = aliases.firstIndex(where: { $0.id == id }) else { return }
        aliases[index].isActive = active
    }

    func delete(id: String) async throws {
        aliases.removeAll { $0.id == id }
    }

    func rename(id: String, label: String, note: String) async throws {
        guard let index = aliases.firstIndex(where: { $0.id == id }) else { return }
        aliases[index].label = label
        aliases[index].note = note
    }

    func signOut() {}

    private static let normal: [Alias] = [
        Alias(id: "1", address: "amber-harbor.0q@icloud.com", label: "Newsletter sign-ups", created: .now.addingTimeInterval(-3600)),
        Alias(id: "2", address: "quiet-maple.7f@icloud.com", label: "Online shopping", note: "Used for store accounts", created: .now.addingTimeInterval(-86400 * 3)),
        Alias(id: "3", address: "cobalt-drift.2k@icloud.com", label: "Travel bookings", created: .now.addingTimeInterval(-86400 * 12)),
        Alias(id: "4", address: "harbor-quiet.5m@icloud.com", label: "Conference tickets", created: .now.addingTimeInterval(-86400 * 40)),
        Alias(id: "5", address: "maple-amber.9c@icloud.com", label: "Beta programs", created: .now.addingTimeInterval(-86400 * 90)),
        Alias(id: "6", address: "drift-cobalt.4x@icloud.com", label: "Old forum account", created: .now.addingTimeInterval(-86400 * 400), isActive: false),
    ]

    private static let worst: [Alias] = {
        var items: [Alias] = [
            Alias(id: "w1", address: "an.unbreakable.and.extremely.long.generated.address.that.keeps.going.and.going.0123456789@icloud.com", label: "A label that someone typed without ever stopping to think about how wide a menu bar panel can reasonably be", note: "A note that is also far too long to fit on a single line of this small panel"),
            Alias(id: "w2", address: "a@icloud.com", label: "X"),
            Alias(id: "w3", address: "no-label.1a@icloud.com", label: ""),
            Alias(id: "w4", address: "emoji.2b@icloud.com", label: "🛍️🛒💳 Shopping 🎁🎉 deals 🔥🔥🔥"),
            Alias(id: "w5", address: "cjk.3c@icloud.com", label: "オンラインショッピング用のメールアドレスです"),
            Alias(id: "w6", address: "rtl.4d@icloud.com", label: "عنوان البريد الإلكتروني للتسوق عبر الإنترنت"),
            Alias(id: "w7", address: "Supercalifragilisticexpialidocious_Pneumonoultramicroscopicsilicovolcanoconiosis@icloud.com", label: "Pneumonoultramicroscopicsilicovolcanoconiosis_Supercalifragilisticexpialidocious"),
        ]
        for index in 0..<400 {
            items.append(Alias(id: "g\(index)", address: "generated-\(index).\(index * 7)@icloud.com", label: "Generated address number \(index)", isActive: index % 5 != 0))
        }
        return items
    }()
}
#endif
