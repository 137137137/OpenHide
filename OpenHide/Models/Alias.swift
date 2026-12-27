import Foundation

nonisolated struct Alias: Identifiable, Hashable, Codable {
    let id: String
    let address: String
    var label: String
    var note: String
    let forwardsTo: String?
    let created: Date?
    var isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id = "anonymousId"
        case address = "hme"
        case label, note
        case forwardsTo = "forwardToEmail"
        case created = "createTimestamp"
        case isActive
    }

    init(id: String, address: String, label: String, note: String = "", forwardsTo: String? = nil, created: Date? = nil, isActive: Bool = true) {
        self.id = id
        self.address = address
        self.label = label
        self.note = note
        self.forwardsTo = forwardsTo
        self.created = created
        self.isActive = isActive
    }

    init(from decoder: any Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        address = try box.decode(String.self, forKey: .address)
        id = try box.decodeIfPresent(String.self, forKey: .id) ?? address
        label = try box.decodeIfPresent(String.self, forKey: .label) ?? ""
        note = try box.decodeIfPresent(String.self, forKey: .note) ?? ""
        forwardsTo = try box.decodeIfPresent(String.self, forKey: .forwardsTo)
        isActive = try box.decodeIfPresent(Bool.self, forKey: .isActive) ?? true
        if let stamp = try box.decodeIfPresent(Double.self, forKey: .created) {
            created = Date(timeIntervalSince1970: stamp > 100_000_000_000 ? stamp / 1000 : stamp)
        } else {
            created = nil
        }
    }

    func encode(to encoder: any Encoder) throws {
        var box = encoder.container(keyedBy: CodingKeys.self)
        try box.encode(id, forKey: .id)
        try box.encode(address, forKey: .address)
        try box.encode(label, forKey: .label)
        try box.encode(note, forKey: .note)
        try box.encodeIfPresent(forwardsTo, forKey: .forwardsTo)
        try box.encodeIfPresent(created.map { $0.timeIntervalSince1970 * 1000 }, forKey: .created)
        try box.encode(isActive, forKey: .isActive)
    }

    var isUnnamed: Bool {
        label.isEmpty || (try? Date(label, strategy: Date.FormatStyle(date: .abbreviated, time: .shortened))) != nil
    }

    var title: String {
        label.isEmpty ? address : label
    }

    func matches(_ query: String) -> Bool {
        let needle = query.trimmingCharacters(in: .whitespaces)
        guard !needle.isEmpty else { return true }
        return [label, address, note].contains { $0.localizedCaseInsensitiveContains(needle) }
    }
}

nonisolated struct Account: Equatable {
    var name: String
    var appleID: String
}

nonisolated enum Unavailable: Equatable {
    case needsICloudPlus
    case webAccessOff
}

nonisolated enum ServiceError: Error, Equatable {
    case signedOut
    case unavailable(Unavailable)
    case offline
    case server(String)

    var message: String {
        switch self {
        case .signedOut: "Signed out of iCloud."
        case .unavailable(.needsICloudPlus): "Hide My Email needs iCloud+."
        case .unavailable(.webAccessOff): "iCloud web access is off."
        case .offline: "You're offline."
        case .server(let text): text
        }
    }
}
