import Foundation

final class GitHubService: GitHubServiceProtocol {
    static let shared = GitHubService()

    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    private static let defaultBaseURL: URL = {
        guard let url = URL(string: "https://api.github.com") else {
            preconditionFailure("Invalid GitHub API base URL")
        }
        return url
    }()

    init(session: URLSession = .shared, baseURL: URL = GitHubService.defaultBaseURL) {
        self.session = session
        self.baseURL = baseURL
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .custom(Self.decodeDate)
    }

    private static func decodeDate(from decoder: Decoder) throws -> Date {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)

        let fractionalFormatter = ISO8601DateFormatter()
        fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = fractionalFormatter.date(from: value) {
            return date
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: value) {
            return date
        }

        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Invalid ISO8601 date: \(value)"
        )
    }

    func fetchUser(username: String) async throws -> GitHubUser {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty else {
            throw ServiceError.userNotFound(username: username)
        }

        let url = baseURL.appendingPathComponent("users/\(trimmedUsername)")
        let request = makeRequest(url: url)
        let data = try await performRequest(request, username: trimmedUsername)

        do {
            return try decoder.decode(GitHubUser.self, from: data)
        } catch {
            throw ServiceError.decodingFailed(error.localizedDescription)
        }
    }

    func fetchRepositories(for username: String) async throws -> [GitHubRepository] {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty else {
            throw ServiceError.userNotFound(username: username)
        }

        let url = baseURL.appendingPathComponent("users/\(trimmedUsername)/repos")
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "sort", value: "updated"),
            URLQueryItem(name: "per_page", value: "30")
        ]

        guard let requestURL = components?.url else {
            throw ServiceError.invalidResponse
        }

        let request = makeRequest(url: requestURL)
        let data = try await performRequest(request, username: trimmedUsername)

        do {
            return try decoder.decode([GitHubRepository].self, from: data)
        } catch {
            throw ServiceError.decodingFailed(error.localizedDescription)
        }
    }

    private func makeRequest(url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("ios-github-search/1.0", forHTTPHeaderField: "User-Agent")
        return request
    }

    private func performRequest(_ request: URLRequest, username: String) async throws -> Data {
        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw ServiceError.invalidResponse
            }

            switch httpResponse.statusCode {
            case 200...299:
                return data
            case 404:
                throw ServiceError.userNotFound(username: username)
            case 403:
                throw ServiceError.rateLimited
            default:
                throw ServiceError.invalidResponse
            }
        } catch let error as ServiceError {
            throw error
        } catch let error as URLError {
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                throw ServiceError.networkUnavailable
            default:
                throw ServiceError.networkUnavailable
            }
        } catch {
            throw ServiceError.from(error)
        }
    }
}
