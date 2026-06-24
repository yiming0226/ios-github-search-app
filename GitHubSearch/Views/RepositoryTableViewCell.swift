import UIKit

final class RepositoryTableViewCell: UITableViewCell {
    static let reuseIdentifier = "RepositoryTableViewCell"

    var onFavoriteTapped: (() -> Void)?

    private let nameLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let metaLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        nil
    }

    func configure(
        with repository: GitHubRepository,
        isFavorite: Bool,
        showsOwner: Bool = false
    ) {
        nameLabel.text = repository.name
        descriptionLabel.text = repository.repositoryDescription ?? "暂无描述"

        var metaParts: [String] = []
        if let language = repository.language {
            metaParts.append(language)
        }
        metaParts.append("⭐ \(repository.stargazersCount)")
        metaParts.append(DateFormatter.relativeString(from: repository.updatedAt))
        if showsOwner {
            metaParts.append("来自 \(repository.ownerLogin)")
        }
        metaLabel.text = metaParts.joined(separator: " · ")

        updateFavoriteButton(isFavorite: isFavorite)
    }

    private func setupViews() {
        accessoryType = .disclosureIndicator
        selectionStyle = .default

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .boldSystemFont(ofSize: 16)
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 2

        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 2

        metaLabel.translatesAutoresizingMaskIntoConstraints = false
        metaLabel.font = .systemFont(ofSize: 13)
        metaLabel.textColor = .tertiaryLabel
        metaLabel.numberOfLines = 2

        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.addTarget(self, action: #selector(favoriteButtonTapped), for: .touchUpInside)

        contentView.addSubview(nameLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(metaLabel)
        contentView.addSubview(favoriteButton)

        NSLayoutConstraint.activate([
            favoriteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            favoriteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            favoriteButton.widthAnchor.constraint(equalToConstant: 44),
            favoriteButton.heightAnchor.constraint(equalToConstant: 44),

            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: favoriteButton.leadingAnchor, constant: -8),

            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),

            metaLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 6),
            metaLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            metaLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            metaLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    private func updateFavoriteButton(isFavorite: Bool) {
        let imageName = isFavorite ? "star.fill" : "star"
        favoriteButton.setImage(UIImage(systemName: imageName), for: .normal)
        favoriteButton.tintColor = isFavorite ? .systemYellow : .systemGray
    }

    @objc private func favoriteButtonTapped() {
        onFavoriteTapped?()
    }
}
