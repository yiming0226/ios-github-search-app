import Foundation
import Observation

@Observable
@MainActor
final class RepoListViewModel {
    let username: String

    private(set) var repositories: [GitHubRepository] = []
    private(set) var isLoading = false
    private(set) var error: ServiceError?

    private let service: GitHubServiceProtocol
    private let favoritesStore: FavoritesStore
    private var loadTask: Task<Void, Never>?

    init(
        username: String,
        service: GitHubServiceProtocol = GitHubService.shared,
        favoritesStore: FavoritesStore = .shared
    ) {
        self.username = username
        self.service = service
        self.favoritesStore = favoritesStore
    }

    func loadRepositories() {
        loadTask?.cancel()
        isLoading = true
        error = nil

        loadTask = Task { [weak self] in
            guard let self else { return }

            do {
                repositories = try await service.fetchRepositories(for: username)
                error = nil
            } catch let serviceError as ServiceError {
                repositories = []
                error = serviceError
            } catch let caughtError {
                repositories = []
                error = ServiceError.from(caughtError)
            }

            isLoading = false
        }
    }

    func retry() {
        loadRepositories()
    }

    func isFavorite(_ repository: GitHubRepository) -> Bool {
        favoritesStore.isFavorite(repository)
    }

    func toggleFavorite(_ repository: GitHubRepository) {
        favoritesStore.toggle(repository)
    }
}
