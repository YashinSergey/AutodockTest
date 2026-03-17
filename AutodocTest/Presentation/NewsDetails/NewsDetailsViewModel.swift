//
//  NewsDetailsViewModel.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

struct NewsDetailsViewModel {
    let newsItem: NewsItem

    var title: String {
        newsItem.title
    }

    var description: String {
        newsItem.description.isEmpty ? "В API нет расширенного описания для этой новости. Откройте источник, чтобы прочитать материал полностью." : newsItem.description
    }

    var category: String {
        newsItem.categoryType
    }

    var publishedAt: String {
        newsItem.publishedDate.newsDisplayString
    }

    var imageURL: URL? {
        newsItem.titleImageURL
    }

    var sourceURL: URL? {
        newsItem.fullURL
    }
}
