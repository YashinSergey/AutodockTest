import UIKit

final class AppFactory {
    private let imageLoader = ImageLoader()

    func makeRootViewController() -> UIViewController {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 30
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData

        let urlSession = URLSession(configuration: configuration)
        let apiClient = APIClient(session: urlSession)
        let repository = NewsRepositoryImpl(apiClient: apiClient)
        let useCase = FetchNewsPageUseCase(repository: repository)
        let viewModel = NewsListViewModel(fetchNewsPage: useCase)
        let viewController = NewsListViewController(viewModel: viewModel, imageLoader: imageLoader)

        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.navigationBar.prefersLargeTitles = true
        navigationController.navigationBar.tintColor = .label

        return navigationController
    }
}
