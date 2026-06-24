import UIKit

final class RepoListViewController: UIViewController {
    private let viewModel: RepoListViewModel

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let stateContainerView = UIView()
    private let refreshControl = UIRefreshControl()

    init(username: String, viewModel: RepoListViewModel? = nil) {
        self.viewModel = viewModel ?? RepoListViewModel(username: username)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel.username
        view.backgroundColor = .systemBackground
        setupTableView()
        setupStateContainer()
        bindViewModel()
        viewModel.loadRepositories()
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
        tableView.keyboardDismissMode = .onDrag

        refreshControl.addTarget(self, action: #selector(refreshTriggered), for: .valueChanged)
        tableView.refreshControl = refreshControl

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
        stateContainerView.backgroundColor = .systemBackground

        view.addSubview(stateContainerView)

        NSLayoutConstraint.activate([
            stateContainerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stateContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stateContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stateContainerView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func bindViewModel() {
        ViewModelObserver.observe(viewModel) { [weak self] model in
            _ = model.isLoading
            _ = model.repositories
            _ = model.error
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
        tableView.reloadData()
    }

    private func render() {
        if refreshControl.isRefreshing, !viewModel.isLoading {
            refreshControl.endRefreshing()
        }

        let showOverlay = viewModel.isLoading && viewModel.repositories.isEmpty
            || viewModel.error != nil && viewModel.repositories.isEmpty

        stateContainerView.isHidden = !showOverlay
        tableView.isHidden = showOverlay

        if showOverlay {
            renderStateContainer()
        } else {
            tableView.reloadData()
        }
    }

    private func renderStateContainer() {
        stateContainerView.subviews.forEach { $0.removeFromSuperview() }

        if viewModel.isLoading {
            addStateView(EmptyStateView.loading())
            return
        }

        if let error = viewModel.error {
            let errorView = ErrorViewFactory.makeView(for: error) { [weak self] in
                self?.viewModel.retry()
            }
            addStateView(errorView)
            return
        }
    }

    private func addStateView(_ stateView: UIView) {
        stateContainerView.addSubview(stateView)
        stateView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stateView.topAnchor.constraint(equalTo: stateContainerView.topAnchor),
            stateView.leadingAnchor.constraint(equalTo: stateContainerView.leadingAnchor),
            stateView.trailingAnchor.constraint(equalTo: stateContainerView.trailingAnchor),
            stateView.bottomAnchor.constraint(equalTo: stateContainerView.bottomAnchor)
        ])
    }

    @objc private func refreshTriggered() {
        viewModel.loadRepositories()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension RepoListViewController: UITableViewDataSource {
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
        cell.configure(with: repository, isFavorite: viewModel.isFavorite(repository))
        cell.onFavoriteTapped = { [weak self] in
            self?.viewModel.toggleFavorite(repository)
            self?.tableView.reloadRows(at: [indexPath], with: .none)
        }
        return cell
    }
}

extension RepoListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let repository = viewModel.repositories[indexPath.row]
        let detailViewController = RepositoryDetailViewController(repository: repository)
        navigationController?.pushViewController(detailViewController, animated: true)
    }
}
