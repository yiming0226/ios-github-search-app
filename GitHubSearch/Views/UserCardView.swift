import UIKit

final class UserCardView: UIView {
    var onViewRepositories: (() -> Void)?

    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let loginLabel = UILabel()
    private let bioLabel = UILabel()
    private let statsStackView = UIStackView()
    private let followersLabel = UILabel()
    private let followingLabel = UILabel()
    private let reposLabel = UILabel()
    private let viewReposButton = UIButton(type: .system)

    private var avatarTask: Task<Void, Never>?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        nil
    }

    func configure(with user: GitHubUser) {
        nameLabel.text = user.displayName
        loginLabel.text = "@\(user.login)"
        bioLabel.text = user.bio?.isEmpty == false ? user.bio : "暂无简介"
        followersLabel.text = formatStat(value: user.followers, title: "Followers")
        followingLabel.text = formatStat(value: user.following, title: "Following")
        reposLabel.text = formatStat(value: user.publicRepos, title: "Repos")
        loadAvatar(from: user.avatarURL)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        layer.borderColor = UIColor.separator.cgColor
    }

    private func setupViews() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 12
        layer.borderWidth = 1
        layer.borderColor = UIColor.separator.cgColor
        translatesAutoresizingMaskIntoConstraints = false

        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 36
        avatarImageView.backgroundColor = .tertiarySystemFill

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .boldSystemFont(ofSize: 20)
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 0

        loginLabel.translatesAutoresizingMaskIntoConstraints = false
        loginLabel.font = .systemFont(ofSize: 15)
        loginLabel.textColor = .secondaryLabel

        bioLabel.translatesAutoresizingMaskIntoConstraints = false
        bioLabel.font = .systemFont(ofSize: 15)
        bioLabel.textColor = .label
        bioLabel.numberOfLines = 0

        statsStackView.translatesAutoresizingMaskIntoConstraints = false
        statsStackView.axis = .horizontal
        statsStackView.distribution = .fillEqually
        statsStackView.spacing = 8

        for label in [followersLabel, followingLabel, reposLabel] {
            label.font = .systemFont(ofSize: 13, weight: .medium)
            label.textColor = .secondaryLabel
            label.textAlignment = .center
            label.numberOfLines = 2
            statsStackView.addArrangedSubview(label)
        }

        viewReposButton.translatesAutoresizingMaskIntoConstraints = false
        viewReposButton.setTitle("查看仓库", for: .normal)
        viewReposButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        viewReposButton.backgroundColor = .systemBlue
        viewReposButton.setTitleColor(.white, for: .normal)
        viewReposButton.layer.cornerRadius = 10
        viewReposButton.addTarget(self, action: #selector(viewReposTapped), for: .touchUpInside)

        addSubview(avatarImageView)
        addSubview(nameLabel)
        addSubview(loginLabel)
        addSubview(bioLabel)
        addSubview(statsStackView)
        addSubview(viewReposButton)

        NSLayoutConstraint.activate([
            avatarImageView.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            avatarImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            avatarImageView.widthAnchor.constraint(equalToConstant: 72),
            avatarImageView.heightAnchor.constraint(equalToConstant: 72),

            nameLabel.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            nameLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),

            loginLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            loginLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            loginLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),

            bioLabel.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 16),
            bioLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            bioLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),

            statsStackView.topAnchor.constraint(equalTo: bioLabel.bottomAnchor, constant: 16),
            statsStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            statsStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),

            viewReposButton.topAnchor.constraint(equalTo: statsStackView.bottomAnchor, constant: 20),
            viewReposButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            viewReposButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            viewReposButton.heightAnchor.constraint(equalToConstant: 48),
            viewReposButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -20)
        ])
    }

    private func formatStat(value: Int, title: String) -> String {
        "\(value)\n\(title)"
    }

    private func loadAvatar(from url: URL?) {
        avatarTask?.cancel()
        avatarImageView.image = UIImage(systemName: "person.circle.fill")
        avatarImageView.tintColor = .tertiaryLabel

        guard let url else { return }

        avatarTask = Task { [weak self] in
            guard let self else { return }
            let image = await ImageLoader.shared.image(for: url)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self.avatarImageView.image = image ?? UIImage(systemName: "person.circle.fill")
                self.avatarImageView.tintColor = image == nil ? .tertiaryLabel : nil
            }
        }
    }

    @objc private func viewReposTapped() {
        onViewRepositories?()
    }
}
