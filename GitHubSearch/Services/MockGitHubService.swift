import Foundation

final class MockGitHubService: GitHubServiceProtocol {
    enum Scenario {
        case success
        case notFound
        case rateLimited
        case networkUnavailable
    }

    var scenario: Scenario = .success
    var delayNanoseconds: UInt64 = 300_000_000

    func fetchUser(username: String) async throws -> GitHubUser {
        try await simulateDelay()
        try throwIfNeeded()

        return GitHubUser(
            login: username,
            name: "The Octocat",
            avatarURL: URL(string: "https://avatars.githubusercontent.com/u/583231?v=4"),
            bio: "GitHub mascot",
            followers: 9500,
            following: 9,
            publicRepos: 8
        )
    }

    func fetchRepositories(for username: String) async throws -> [GitHubRepository] {
        try await simulateDelay()
        try throwIfNeeded()

        let now = Date()
        return [
            GitHubRepository(
                id: 101,
                name: "Hello-World",
                fullName: "\(username)/Hello-World",
                repositoryDescription: "My first repository on GitHub!",
                htmlURL: URL(string: "https://github.com/\(username)/Hello-World"),
                language: "Swift",
                stargazersCount: 2000,
                forksCount: 1500,
                updatedAt: now,
                ownerLogin: username
            ),
            GitHubRepository(
                id: 102,
                name: "Spoon-Knife",
                fullName: "\(username)/Spoon-Knife",
                repositoryDescription: "This repo is for demonstration purposes only.",
                htmlURL: URL(string: "https://github.com/\(username)/Spoon-Knife"),
                language: nil,
                stargazersCount: 1200,
                forksCount: 800,
                updatedAt: now.addingTimeInterval(-86_400),
                ownerLogin: username
            )
        ]
    }

    private func simulateDelay() async throws {
        try await Task.sleep(nanoseconds: delayNanoseconds)
    }

    private func throwIfNeeded() throws {
        switch scenario {
        case .success:
            return
        case .notFound:
            throw ServiceError.userNotFound(username: "test")
        case .rateLimited:
            throw ServiceError.rateLimited
        case .networkUnavailable:
            throw ServiceError.networkUnavailable
        }
    }
}
