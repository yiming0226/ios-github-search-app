import UIKit

final class RepositoryDetailViewController: UIViewController {
    private let viewModel: RepositoryDetailViewModel

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let fullNameLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let metaLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)
    private let openGitHubButton = UIButton(type: .system)

    init(repository: GitHubRepository, viewModel: RepositoryDetailViewModel? = nil) {
        self.viewModel = viewModel ?? RepositoryDetailViewModel(repository: repository)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupViews()
        bindViewModel()
        render()
    }

    private func setupViews() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        fullNameLabel.translatesAutoresizingMaskIntoConstraints = false
        fullNameLabel.font = .boldSystemFont(ofSize: 22)
        fullNameLabel.textColor = .label
        fullNameLabel.numberOfLines = 0

        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .systemFont(ofSize: 16)
        descriptionLabel.textColor = .label
        descriptionLabel.numberOfLines = 0

        metaLabel.translatesAutoresizingMaskIntoConstraints = false
        metaLabel.font = .systemFont(ofSize: 15)
        metaLabel.textColor = .secondaryLabel
        metaLabel.numberOfLines = 0

        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.addTarget(self, action: #selector(favoriteButtonTapped), for: .touchUpInside)

        openGitHubButton.translatesAutoresizingMaskIntoConstraints = false
        openGitHubButton.setTitle("在 Safari 打开", for: .normal)
        openGitHubButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        openGitHubButton.backgroundColor = .systemBlue
        openGitHubButton.setTitleColor(.white, for: .normal)
        openGitHubButton.layer.cornerRadius = 10
        openGitHubButton.addTarget(self, action: #selector(openGitHubButtonTapped), for: .touchUpInside)

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(fullNameLabel)
        contentView.addSubview(favoriteButton)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(metaLabel)
        contentView.addSubview(openGitHubButton)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            fullNameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            fullNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            fullNameLabel.trailingAnchor.constraint(equalTo: favoriteButton.leadingAnchor, constant: -12),

            favoriteButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            favoriteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            favoriteButton.widthAnchor.constraint(equalToConstant: 44),
            favoriteButton.heightAnchor.constraint(equalToConstant: 44),

            metaLabel.topAnchor.constraint(equalTo: fullNameLabel.bottomAnchor, constant: 8),
            metaLabel.leadingAnchor.constraint(equalTo: fullNameLabel.leadingAnchor),
            metaLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            descriptionLabel.topAnchor.constraint(equalTo: metaLabel.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: fullNameLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            openGitHubButton.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 32),
            openGitHubButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            openGitHubButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            openGitHubButton.heightAnchor.constraint(equalToConstant: 48),
            openGitHubButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func bindViewModel() {
        ViewModelObserver.observe(viewModel) { [weak self] model in
            _ = model.isFavorite
            _ = model.repository
        } onChange: { [weak self] in
            self?.render()
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(favoritesDidChange),
            name: .favoritesDidChange,
            object: nil
        )
    }

    @objc private func favoritesDidChange() {
        render()
    }

    private func render() {
        let repository = viewModel.repository
        title = repository.name
        fullNameLabel.text = repository.fullName
        descriptionLabel.text = repository.repositoryDescription ?? "暂无描述"

        var metaParts: [String] = []
        if let language = repository.language {
            metaParts.append(language)
        }
        metaParts.append("⭐ \(repository.stargazersCount)")
        metaParts.append("Fork \(repository.forksCount)")
        metaParts.append("更新于 \(DateFormatter.relativeString(from: repository.updatedAt))")
        metaLabel.text = metaParts.joined(separator: " · ")

        let imageName = viewModel.isFavorite ? "star.fill" : "star"
        favoriteButton.setImage(UIImage(systemName: imageName), for: .normal)
        favoriteButton.tintColor = viewModel.isFavorite ? .systemYellow : .systemGray

        openGitHubButton.isEnabled = repository.htmlURL != nil
        openGitHubButton.alpha = repository.htmlURL == nil ? 0.5 : 1.0
    }

    @objc private func favoriteButtonTapped() {
        viewModel.toggleFavorite()
    }

    @objc private func openGitHubButtonTapped() {
        guard let url = viewModel.repository.htmlURL else { return }
        UIApplication.shared.open(url)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
