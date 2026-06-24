import Foundation
import Observation

@Observable
@MainActor
final class FavoritesViewModel {
    private(set) var repositories: [GitHubRepository] = []

    private let favoritesStore: FavoritesStore

    init(favoritesStore: FavoritesStore = .shared) {
        self.favoritesStore = favoritesStore
    }

    func reload() {
        repositories = favoritesStore.allRepositories()
    }

    func remove(at index: Int) {
        guard repositories.indices.contains(index) else { return }
        let repository = repositories[index]
        favoritesStore.remove(repository)
        reload()
    }

    func remove(_ repository: GitHubRepository) {
        favoritesStore.remove(repository)
        reload()
    }
}
