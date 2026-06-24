import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()

        let searchNavigationController = UINavigationController(
            rootViewController: SearchViewController(viewModel: SearchViewModel())
        )
        searchNavigationController.tabBarItem = UITabBarItem(
            title: "搜索",
            image: UIImage(systemName: "magnifyingglass"),
            selectedImage: UIImage(systemName: "magnifyingglass")
        )

        let favoritesNavigationController = UINavigationController(
            rootViewController: FavoritesViewController(viewModel: FavoritesViewModel())
        )
        favoritesNavigationController.tabBarItem = UITabBarItem(
            title: "收藏",
            image: UIImage(systemName: "star"),
            selectedImage: UIImage(systemName: "star.fill")
        )

        viewControllers = [searchNavigationController, favoritesNavigationController]
    }
}
