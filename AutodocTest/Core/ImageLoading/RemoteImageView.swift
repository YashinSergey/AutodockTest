//
//  RemoteImageView.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import UIKit

final class RemoteImageView: UIImageView {
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private var loadTask: Task<Void, Never>?

    convenience init() {
        self.init(frame: .zero)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    deinit {
        loadTask?.cancel()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = 18
    }

    func setImage(
        from url: URL?,
        imageLoader: ImageLoader,
        placeholder: UIImage? = UIImage(systemName: "photo")
    ) {
        loadTask?.cancel()
        image = placeholder
        tintColor = .tertiaryLabel
        activityIndicator.startAnimating()

        guard let url else {
            activityIndicator.stopAnimating()
            return
        }

        loadTask = Task { [weak self] in
            let loadedImage = await imageLoader.image(for: url)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                self?.activityIndicator.stopAnimating()
                self?.image = loadedImage ?? placeholder
            }
        }
    }

    func cancelLoading() {
        loadTask?.cancel()
        loadTask = nil
        activityIndicator.stopAnimating()
    }

    private func configure() {
        clipsToBounds = true
        contentMode = .scaleAspectFill
        backgroundColor = .tertiarySystemFill
        preferredSymbolConfiguration = .init(pointSize: 28, weight: .regular)

        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}
