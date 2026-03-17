//
//  NewsCollectionViewCell.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import UIKit

final class NewsCollectionViewCell: UICollectionViewCell {
    private let cardView = UIView()
    private let newsImageView = RemoteImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let metaLabel = UILabel()
    private let stackView = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        newsImageView.cancelLoading()
        newsImageView.image = UIImage(systemName: "photo")
        titleLabel.text = nil
        subtitleLabel.text = nil
        metaLabel.text = nil
    }

    func configure(with item: NewsItem, imageLoader: ImageLoader) {
        titleLabel.text = item.title
        subtitleLabel.text = item.description
        metaLabel.text = "\(item.categoryType) • \(item.publishedDate.newsDisplayString)"
        newsImageView.setImage(from: item.titleImageURL, imageLoader: imageLoader)
    }

    private func configure() {
        contentView.backgroundColor = .clear

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .secondarySystemBackground
        cardView.layer.cornerRadius = 24
        cardView.layer.cornerCurve = .continuous
        cardView.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        cardView.layer.shadowOpacity = 1
        cardView.layer.shadowRadius = 16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 10)

        newsImageView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 2
        titleLabel.textColor = .label

        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.numberOfLines = 3
        subtitleLabel.textColor = .secondaryLabel

        metaLabel.font = .preferredFont(forTextStyle: .caption1)
        metaLabel.adjustsFontForContentSizeCategory = true
        metaLabel.numberOfLines = 2
        metaLabel.textColor = .tertiaryLabel

        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(subtitleLabel)
        stackView.addArrangedSubview(metaLabel)

        contentView.addSubview(cardView)
        cardView.addSubview(newsImageView)
        cardView.addSubview(stackView)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            newsImageView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            newsImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 14),
            newsImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -14),
            newsImageView.heightAnchor.constraint(equalToConstant: 180),

            stackView.topAnchor.constraint(equalTo: newsImageView.bottomAnchor, constant: 14),
            stackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])
    }
}
