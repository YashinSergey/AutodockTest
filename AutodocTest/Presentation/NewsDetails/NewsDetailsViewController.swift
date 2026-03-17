//
//  NewsDetailsViewController.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import SafariServices
import UIKit

final class NewsDetailsViewController: UIViewController {
    private let viewModel: NewsDetailsViewModel
    private let imageLoader: ImageLoader

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let imageView = RemoteImageView()
    private let titleLabel = UILabel()
    private let metaLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let sourceButton = UIButton(type: .system)

    init(viewModel: NewsDetailsViewModel, imageLoader: ImageLoader) {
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
        render()
    }

    private func configureUI() {
        view.backgroundColor = .systemBackground
        title = "Новость"

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .preferredFont(forTextStyle: .largeTitle)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 0

        metaLabel.font = .preferredFont(forTextStyle: .subheadline)
        metaLabel.adjustsFontForContentSizeCategory = true
        metaLabel.textColor = .secondaryLabel
        metaLabel.numberOfLines = 0

        descriptionLabel.font = .preferredFont(forTextStyle: .body)
        descriptionLabel.adjustsFontForContentSizeCategory = true
        descriptionLabel.textColor = .label
        descriptionLabel.numberOfLines = 0

        sourceButton.configuration = .filled()
        sourceButton.configuration?.cornerStyle = .large
        sourceButton.setTitle("Открыть источник", for: .normal)
        sourceButton.addTarget(self, action: #selector(openSource), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [titleLabel, metaLabel, descriptionLabel, sourceButton])
        stackView.axis = .vertical
        stackView.spacing = 18
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(imageView)
        contentView.addSubview(stackView)

        let maxWidthConstraint = stackView.widthAnchor.constraint(lessThanOrEqualToConstant: 720)
        maxWidthConstraint.priority = .required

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

            imageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            imageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            imageView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 20),
            imageView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -20),
            imageView.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.9),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: 0.55),

            stackView.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 24),
            stackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 24),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -24),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            maxWidthConstraint
        ])
    }

    private func render() {
        titleLabel.text = viewModel.title
        metaLabel.text = "\(viewModel.category) • \(viewModel.publishedAt)"
        descriptionLabel.text = viewModel.description
        sourceButton.isHidden = viewModel.sourceURL == nil
        imageView.setImage(from: viewModel.imageURL, imageLoader: imageLoader)
    }

    @objc
    private func openSource() {
        guard let url = viewModel.sourceURL else { return }
        let safariViewController = SFSafariViewController(url: url)
        present(safariViewController, animated: true)
    }
}
