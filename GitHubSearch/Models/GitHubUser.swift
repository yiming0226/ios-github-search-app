import Foundation

struct GitHubUser: Codable, Equatable {
    let login: String
    let name: String?
    let avatarURL: URL?
    let bio: String?
    let followers: Int
    let following: Int
    let publicRepos: Int

    enum CodingKeys: String, CodingKey {
        case login
        case name
        case bio
        case followers
        case following
        case avatarURL = "avatar_url"
        case publicRepos = "public_repos"
    }

    var displayName: String {
        if let name, !name.isEmpty {
            return name
        }
        return login
    }
}
