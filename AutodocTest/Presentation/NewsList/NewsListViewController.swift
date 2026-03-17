//
//  NewsListViewController.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Combine
import UIKit

final class NewsListViewController: UIViewController {
    private enum Section {
        case main
    }

    private let viewModel: NewsListViewModel
    private let imageLoader: ImageLoader
    private var cancellables = Set<AnyCancellable>()

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 80, right: 0)
        collectionView.register(NewsCollectionViewCell.self, forCellWithReuseIdentifier: NewsCollectionViewCell.reuseIdentifier)
        return collectionView
    }()

    private lazy var dataSource: UICollectionViewDiffableDataSource<Section, NewsItem> = makeDataSource()

    private let loadingView = UIActivityIndicatorView(style: .large)
    private let messageView = MessageView()
    private let paginationContainer = UIView()
    private let paginationIndicator = UIActivityIndicatorView(style: .medium)
    private let paginationLabel = UILabel()
    private let paginationRetryButton = UIButton(type: .system)

    init(viewModel: NewsListViewModel, imageLoader: ImageLoader) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        bindViewModel()
        viewModel.loadInitialIfNeeded()
    }

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate { _ in
            self.collectionView.setCollectionViewLayout(self.makeLayout(), animated: false)
        }
    }

    private func bindViewModel() {
        viewModel.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.applySnapshot(items: items)
            }
            .store(in: &cancellables)

        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.render(state: state)
            }
            .store(in: &cancellables)

        Publishers.CombineLatest(viewModel.$isPaginationLoading, viewModel.$paginationErrorMessage)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading, message in
                self?.renderPagination(isLoading: isLoading, message: message)
            }
            .store(in: &cancellables)
    }

    private func configureUI() {
        title = "Autodoc News"
        view.backgroundColor = .systemBackground

        loadingView.translatesAutoresizingMaskIntoConstraints = false
        loadingView.hidesWhenStopped = true

        paginationContainer.translatesAutoresizingMaskIntoConstraints = false
        paginationContainer.backgroundColor = .secondarySystemBackground.withAlphaComponent(0.98)
        paginationContainer.layer.cornerRadius = 18
        paginationContainer.layer.cornerCurve = .continuous
        paginationContainer.isHidden = true

        paginationIndicator.translatesAutoresizingMaskIntoConstraints = false

        paginationLabel.translatesAutoresizingMaskIntoConstraints = false
        paginationLabel.font = .preferredFont(forTextStyle: .footnote)
        paginationLabel.adjustsFontForContentSizeCategory = true
        paginationLabel.textColor = .secondaryLabel
        paginationLabel.numberOfLines = 2

        paginationRetryButton.translatesAutoresizingMaskIntoConstraints = false
        paginationRetryButton.setTitle("Повторить", for: .normal)
        paginationRetryButton.addTarget(self, action: #selector(retryPagination), for: .touchUpInside)

        view.addSubview(collectionView)
        view.addSubview(loadingView)
        view.addSubview(messageView)
        view.addSubview(paginationContainer)
        paginationContainer.addSubview(paginationIndicator)
        paginationContainer.addSubview(paginationLabel)
        paginationContainer.addSubview(paginationRetryButton)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            messageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            messageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            messageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            messageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            paginationContainer.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            paginationContainer.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
            paginationContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            paginationContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),

            paginationIndicator.leadingAnchor.constraint(equalTo: paginationContainer.leadingAnchor, constant: 14),
            paginationIndicator.centerYAnchor.constraint(equalTo: paginationContainer.centerYAnchor),

            paginationLabel.topAnchor.constraint(equalTo: paginationContainer.topAnchor, constant: 12),
            paginationLabel.leadingAnchor.constraint(equalTo: paginationIndicator.trailingAnchor, constant: 10),
            paginationLabel.bottomAnchor.constraint(equalTo: paginationContainer.bottomAnchor, constant: -12),

            paginationRetryButton.leadingAnchor.constraint(equalTo: paginationLabel.trailingAnchor, constant: 12),
            paginationRetryButton.trailingAnchor.constraint(equalTo: paginationContainer.trailingAnchor, constant: -14),
            paginationRetryButton.centerYAnchor.constraint(equalTo: paginationContainer.centerYAnchor)
        ])
    }

    private func render(state: NewsListViewModel.ViewState) {
        switch state {
        case .idle:
            break
        case .initialLoading:
            collectionView.isHidden = true
            messageView.isHidden = true
            loadingView.startAnimating()
        case .loaded:
            collectionView.isHidden = false
            messageView.isHidden = true
            loadingView.stopAnimating()
        case .empty:
            collectionView.isHidden = false
            loadingView.stopAnimating()
            messageView.isHidden = false
            messageView.configure(
                image: UIImage(systemName: "newspaper"),
                title: "Пока пусто",
                message: "Сервис не вернул новости. Попробуйте обновить экран немного позже.",
                actionTitle: "Повторить"
            ) { [weak self] in
                self?.viewModel.loadInitial()
            }
        case .error(let message):
            collectionView.isHidden = true
            loadingView.stopAnimating()
            messageView.isHidden = false
            messageView.configure(
                image: UIImage(systemName: "wifi.exclamationmark"),
                title: "Не удалось загрузить ленту",
                message: message,
                actionTitle: "Попробовать снова"
            ) { [weak self] in
                self?.viewModel.loadInitial()
            }
        }
    }

    private func renderPagination(isLoading: Bool, message: String?) {
        switch (isLoading, message) {
        case (true, _):
            paginationContainer.isHidden = false
            paginationIndicator.startAnimating()
            paginationLabel.text = "Загружаем еще новости..."
            paginationRetryButton.isHidden = true
        case (false, .some(let message)):
            paginationContainer.isHidden = false
            paginationIndicator.stopAnimating()
            paginationLabel.text = message
            paginationRetryButton.isHidden = false
        default:
            paginationIndicator.stopAnimating()
            paginationContainer.isHidden = true
        }
    }

    private func makeDataSource() -> UICollectionViewDiffableDataSource<Section, NewsItem> {
        UICollectionViewDiffableDataSource(collectionView: collectionView) { [weak self] collectionView, indexPath, item in
            guard let self,
                  let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: NewsCollectionViewCell.reuseIdentifier,
                    for: indexPath
                  ) as? NewsCollectionViewCell else {
                return UICollectionViewCell()
            }

            cell.configure(with: item, imageLoader: imageLoader)
            return cell
        }
    }

    private func applySnapshot(items: [NewsItem], animatingDifferences: Bool = true) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, NewsItem>()
        snapshot.appendSections([.main])
        snapshot.appendItems(items, toSection: .main)
        dataSource.apply(snapshot, animatingDifferences: animatingDifferences)
    }

    private func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { [weak self] _, environment in
            let columns = self?.numberOfColumns(for: environment.container.effectiveContentSize.width) ?? 1
            let spacing: CGFloat = 16

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(320)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)

            let groupHeight: CGFloat = columns == 1 ? 320 : 340
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(groupHeight)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, repeatingSubitem: item, count: columns)
            group.interItemSpacing = .fixed(spacing)

            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 16, trailing: 16)
            section.interGroupSpacing = spacing

            return section
        }
    }

    private func numberOfColumns(for width: CGFloat) -> Int {
        let idiom = traitCollection.userInterfaceIdiom
        switch idiom {
        case .pad:
            return width > 1100 ? 3 : 2
        default:
            return 1
        }
    }

    @objc
    private func retryPagination() {
        viewModel.retryPagination()
    }
}

extension NewsListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }

        let detailViewModel = NewsDetailsViewModel(newsItem: item)
        let detailViewController = NewsDetailsViewController(viewModel: detailViewModel, imageLoader: imageLoader)
        navigationController?.pushViewController(detailViewController, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        viewModel.loadNextPageIfNeeded(currentItem: item)
    }
}
