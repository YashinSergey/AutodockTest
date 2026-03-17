//
//  NewsMapper.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

enum NewsItemMapperError: Error {
    case invalidPublishedDate(String)
}

extension NewsItemMapperError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidPublishedDate(let value):
            return "Не удалось распарсить дату новости: \(value)"
        }
    }
}

enum NewsItemMapper {
    static func map(_ dto: NewsItemDTO, dateParser: DateParser = .autodoc) throws -> NewsItem {
        guard let publishedDate = dateParser.date(from: dto.publishedDate) else {
            throw NewsItemMapperError.invalidPublishedDate(dto.publishedDate)
        }

        return NewsItem(
            id: dto.id,
            title: dto.title,
            description: dto.description,
            publishedDate: publishedDate,
            url: dto.url,
            fullURL: URL(string: dto.fullUrl),
            titleImageURL: dto.titleImageUrl.flatMap(URL.init(string:)),
            categoryType: dto.categoryType
        )
    }
}
