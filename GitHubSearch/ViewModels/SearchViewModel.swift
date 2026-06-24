import Foundation
import Observation

@Observable
@MainActor
final class SearchViewModel {
    private(set) var user: GitHubUser?
    private(set) var isLoading = false
    private(set) var error: ServiceError?
    private(set) var lastQuery = ""

    private let service: GitHubServiceProtocol
    private let cache: UserSearchCache
    private var searchTask: Task<Void, Never>?

    init(
        service: GitHubServiceProtocol = GitHubService.shared,
        cache: UserSearchCache = .shared
    ) {
        self.service = service
        self.cache = cache
    }

    func search(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            clearResults()
            return
        }

        lastQuery = trimmedQuery
        searchTask?.cancel()

        if let cachedUser = cache.user(for: trimmedQuery) {
            user = cachedUser
            error = nil
            isLoading = false
            return
        }

        isLoading = true
        error = nil
        user = nil

        searchTask = Task { [weak self] in
            guard let self else { return }

            do {
                let fetchedUser = try await service.fetchUser(username: trimmedQuery)
                guard !Task.isCancelled else { return }

                cache.store(fetchedUser, for: trimmedQuery)
                user = fetchedUser
                error = nil
            } catch let serviceError as ServiceError {
                guard !Task.isCancelled else { return }
                user = nil
                error = serviceError
            } catch let caughtError {
                guard !Task.isCancelled else { return }
                user = nil
                error = ServiceError.from(caughtError)
            }

            isLoading = false
        }
    }

    func retry() {
        guard !lastQuery.isEmpty else { return }
        search(query: lastQuery)
    }

    func clearResults() {
        searchTask?.cancel()
        user = nil
        error = nil
        isLoading = false
        lastQuery = ""
    }
}
