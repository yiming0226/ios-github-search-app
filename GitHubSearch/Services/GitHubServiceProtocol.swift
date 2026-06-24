import Foundation

protocol GitHubServiceProtocol {
    func fetchUser(username: String) async throws -> GitHubUser
    func fetchRepositories(for username: String) async throws -> [GitHubRepository]
}
