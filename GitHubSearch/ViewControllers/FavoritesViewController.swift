import UIKit

final class FavoritesViewController: UIViewController {
    private let viewModel: FavoritesViewModel

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let stateContainerView = UIView()

    init(viewModel: FavoritesViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "收藏"
        view.backgroundColor = .systemBackground
        setupTableView()
        setupStateContainer()
        bindViewModel()
        viewModel.reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.reload()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 96
        tableView.register(
            RepositoryTableViewCell.self,
            forCellReuseIdentifier: RepositoryTableViewCell.reuseIdentifier
        )

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupStateContainer() {
        stateContainerView.translatesAutoresizingMaskIntoConstraints = false
        stateContainerView.isHidden = true

        view.addSubview(stateContainerView)

        NSLayoutConstraint.activate([
            stateContainerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stateContainerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stateContainerView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            stateContainerView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func bindViewModel() {
        ViewModelObserver.observe(viewModel) { [weak self] model in
            _ = model.repositories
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
        viewModel.reload()
    }

    private func render() {
        let isEmpty = viewModel.repositories.isEmpty
        stateContainerView.isHidden = !isEmpty
        tableView.isHidden = isEmpty

        if isEmpty {
            renderEmptyState()
        } else {
            tableView.reloadData()
        }
    }

    private func renderEmptyState() {
        stateContainerView.subviews.forEach { $0.removeFromSuperview() }

        let emptyView = EmptyStateView.make(
            systemImage: "star",
            title: "暂无收藏",
            message: "在仓库列表或详情页点击 ⭐ 收藏感兴趣的仓库"
        )
        stateContainerView.addSubview(emptyView)
        emptyView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            emptyView.topAnchor.constraint(equalTo: stateContainerView.topAnchor),
            emptyView.leadingAnchor.constraint(equalTo: stateContainerView.leadingAnchor),
            emptyView.trailingAnchor.constraint(equalTo: stateContainerView.trailingAnchor),
            emptyView.bottomAnchor.constraint(equalTo: stateContainerView.bottomAnchor)
        ])
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension FavoritesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.repositories.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: RepositoryTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? RepositoryTableViewCell else {
            return UITableViewCell()
        }

        let repository = viewModel.repositories[indexPath.row]
        cell.configure(with: repository, isFavorite: true, showsOwner: true)
        cell.onFavoriteTapped = { [weak self] in
            self?.viewModel.remove(at: indexPath.row)
        }
        return cell
    }
}

extension FavoritesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let repository = viewModel.repositories[indexPath.row]
        let detailViewController = RepositoryDetailViewController(repository: repository)
        navigationController?.pushViewController(detailViewController, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] _, _, completion in
            self?.viewModel.remove(at: indexPath.row)
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}
