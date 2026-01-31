import Foundation
import KeychainAccess

final class KeychainStore {
    static let shared = KeychainStore()

    enum Key: String {
        case userId
        case apiKey
    }

    private let keychain: Keychain

    private init(service: String = Bundle.main.bundleIdentifier ?? "SmartThings") {
        self.keychain = Keychain(service: service)
            .accessibility(.afterFirstUnlock)
    }

    // MARK: - Generic (String key/value)

    /// 通用写入：只需要传入 `key` 和 `value`。`value == nil` 等价于删除。
    func set(_ value: String?, forKey key: String) throws {
        if let value {
            try keychain.set(value, key: key)
        } else {
            try keychain.remove(key)
        }
    }

    /// 通用读取：只需要传入 `key`
    func getString(forKey key: String) throws -> String? {
        try keychain.get(key)
    }

    /// 通用删除：只需要传入 `key`
    func remove(forKey key: String) throws {
        try keychain.remove(key)
    }

    // MARK: - Convenience

    var userId: String? {
        get { try? getString(.userId) }
        set {
            if let newValue {
                try? set(newValue, for: .userId)
            } else {
                try? remove(.userId)
            }
        }
    }

    var apiKey: String? {
        get { try? getString(.apiKey) }
        set {
            if let newValue {
                try? set(newValue, for: .apiKey)
            } else {
                try? remove(.apiKey)
            }
        }
    }

    func saveAuth(userId: String, apiKey: String) throws {
        try set(userId, for: .userId)
        try set(apiKey, for: .apiKey)
    }

    func clearAuth() throws {
        try remove(.userId)
        try remove(.apiKey)
    }

    func set(_ value: String, for key: Key) throws {
        try keychain.set(value, key: key.rawValue)
    }

    func getString(_ key: Key) throws -> String? {
        try keychain.get(key.rawValue)
    }

    func remove(_ key: Key) throws {
        try keychain.remove(key.rawValue)
    }

    func removeAll() throws {
        try keychain.removeAll()
    }
}
