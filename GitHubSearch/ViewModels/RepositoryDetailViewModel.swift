import Foundation
import Observation

@Observable
@MainActor
final class RepositoryDetailViewModel {
    let repository: GitHubRepository

    private let favoritesStore: FavoritesStore

    init(repository: GitHubRepository, favoritesStore: FavoritesStore = .shared) {
        self.repository = repository
        self.favoritesStore = favoritesStore
    }

    var isFavorite: Bool {
        favoritesStore.isFavorite(repository)
    }

    func toggleFavorite() {
        favoritesStore.toggle(repository)
    }
}
