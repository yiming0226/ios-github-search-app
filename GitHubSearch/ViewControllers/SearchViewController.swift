import UIKit

final class SearchViewController: UIViewController {
    private let viewModel: SearchViewModel

    private let searchBar = UISearchBar()
    private let contentStackView = UIStackView()
    private let stateContainerView = UIView()
    private let userCardView = UserCardView()

    init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "搜索用户"
        view.backgroundColor = .systemBackground
        setupSearchBar()
        setupContent()
        bindViewModel()
        render()
    }

    private func setupSearchBar() {
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = "输入 GitHub 用户名"
        searchBar.delegate = self
        searchBar.autocapitalizationType = .none
        searchBar.autocorrectionType = .no
        searchBar.returnKeyType = .search

        view.addSubview(searchBar)

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupContent() {
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.axis = .vertical
        contentStackView.spacing = 16

        stateContainerView.translatesAutoresizingMaskIntoConstraints = false

        userCardView.onViewRepositories = { [weak self] in
            self?.openRepositories()
        }

        view.addSubview(contentStackView)
        contentStackView.addArrangedSubview(stateContainerView)
        contentStackView.addArrangedSubview(userCardView)

        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 16),
            contentStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func bindViewModel() {
        ViewModelObserver.observe(viewModel) { [weak self] model in
            _ = model.isLoading
            _ = model.user
            _ = model.error
            _ = model.lastQuery
        } onChange: { [weak self] in
            self?.render()
        }
    }

    private func render() {
        let hasUser = viewModel.user != nil
        userCardView.isHidden = !hasUser
        stateContainerView.isHidden = hasUser

        if let user = viewModel.user {
            userCardView.configure(with: user)
        }

        if !hasUser {
            renderStateContainer()
        } else {
            stateContainerView.subviews.forEach { $0.removeFromSuperview() }
        }
    }

    private func renderStateContainer() {
        stateContainerView.subviews.forEach { $0.removeFromSuperview() }

        if viewModel.isLoading {
            let loadingView = EmptyStateView.loading()
            addStateView(loadingView)
            return
        }

        if let error = viewModel.error {
            let errorView = ErrorViewFactory.makeView(for: error) { [weak self] in
                self?.viewModel.retry()
            }
            addStateView(errorView)
            return
        }

        if viewModel.user == nil {
            let placeholder = EmptyStateView.make(
                systemImage: "magnifyingglass",
                title: "搜索 GitHub 用户",
                message: "输入用户名后点搜索或收起键盘"
            )
            addStateView(placeholder)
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

    private func openRepositories() {
        guard let user = viewModel.user else { return }
        let repoListViewController = RepoListViewController(username: user.login)
        navigationController?.pushViewController(repoListViewController, animated: true)
    }

    private func performSearch() {
        view.endEditing(true)
        viewModel.search(query: searchBar.text ?? "")
    }
}

extension SearchViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        performSearch()
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        let trimmed = (searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        viewModel.search(query: trimmed)
    }
}
