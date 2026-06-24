import Foundation

extension Notification.Name {
    static let favoritesDidChange = Notification.Name("FavoritesStoreDidChange")
}

final class FavoritesStore {
    static let shared = FavoritesStore()

    @CodableUserDefault(key: "favorite_repositories", defaultValue: [])
    private var storedRepositories: [GitHubRepository]

    private init() {}

    func allRepositories() -> [GitHubRepository] {
        storedRepositories
    }

    func isFavorite(_ repository: GitHubRepository) -> Bool {
        storedRepositories.contains(where: { $0.id == repository.id })
    }

    func add(_ repository: GitHubRepository) {
        guard !isFavorite(repository) else { return }
        storedRepositories.append(repository)
        notifyChange()
    }

    func remove(_ repository: GitHubRepository) {
        storedRepositories.removeAll(where: { $0.id == repository.id })
        notifyChange()
    }

    func toggle(_ repository: GitHubRepository) {
        if isFavorite(repository) {
            remove(repository)
        } else {
            add(repository)
        }
    }

    private func notifyChange() {
        NotificationCenter.default.post(name: .favoritesDidChange, object: self)
    }
}
