import Foundation

final class UserSearchCache {
    static let shared = UserSearchCache()

    private struct Entry {
        let user: GitHubUser
        let timestamp: Date
    }

    private var storage: [String: Entry] = [:]
    private let ttl: TimeInterval = 5 * 60

    private init() {}

    func user(for username: String) -> GitHubUser? {
        let key = normalized(username)
        guard let entry = storage[key] else { return nil }
        guard Date().timeIntervalSince(entry.timestamp) < ttl else {
            storage.removeValue(forKey: key)
            return nil
        }
        return entry.user
    }

    func store(_ user: GitHubUser, for username: String) {
        let key = normalized(username)
        storage[key] = Entry(user: user, timestamp: Date())
    }

    func clear() {
        storage.removeAll()
    }

    private func normalized(_ username: String) -> String {
        username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
