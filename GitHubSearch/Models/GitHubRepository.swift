import Foundation

struct GitHubRepository: Codable, Equatable, Identifiable {
    let id: Int
    let name: String
    let fullName: String
    let repositoryDescription: String?
    let htmlURL: URL?
    let language: String?
    let stargazersCount: Int
    let forksCount: Int
    let updatedAt: Date
    let ownerLogin: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case fullName = "full_name"
        case repositoryDescription = "description"
        case htmlURL = "html_url"
        case language
        case stargazersCount = "stargazers_count"
        case forksCount = "forks_count"
        case updatedAt = "updated_at"
        case owner
    }

    enum OwnerKeys: String, CodingKey {
        case login
    }

    init(
        id: Int,
        name: String,
        fullName: String,
        repositoryDescription: String?,
        htmlURL: URL?,
        language: String?,
        stargazersCount: Int,
        forksCount: Int,
        updatedAt: Date,
        ownerLogin: String
    ) {
        self.id = id
        self.name = name
        self.fullName = fullName
        self.repositoryDescription = repositoryDescription
        self.htmlURL = htmlURL
        self.language = language
        self.stargazersCount = stargazersCount
        self.forksCount = forksCount
        self.updatedAt = updatedAt
        self.ownerLogin = ownerLogin
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        fullName = try container.decode(String.self, forKey: .fullName)
        repositoryDescription = try container.decodeIfPresent(String.self, forKey: .repositoryDescription)
        htmlURL = try container.decodeIfPresent(URL.self, forKey: .htmlURL)
        language = try container.decodeIfPresent(String.self, forKey: .language)
        stargazersCount = try container.decode(Int.self, forKey: .stargazersCount)
        forksCount = try container.decode(Int.self, forKey: .forksCount)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)

        let ownerContainer = try container.nestedContainer(keyedBy: OwnerKeys.self, forKey: .owner)
        ownerLogin = try ownerContainer.decode(String.self, forKey: .login)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(fullName, forKey: .fullName)
        try container.encodeIfPresent(repositoryDescription, forKey: .repositoryDescription)
        try container.encodeIfPresent(htmlURL, forKey: .htmlURL)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encode(stargazersCount, forKey: .stargazersCount)
        try container.encode(forksCount, forKey: .forksCount)
        try container.encode(updatedAt, forKey: .updatedAt)

        var ownerContainer = container.nestedContainer(keyedBy: OwnerKeys.self, forKey: .owner)
        try ownerContainer.encode(ownerLogin, forKey: .login)
    }
}
