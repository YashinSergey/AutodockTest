//
//  NewsRepositoryImpl.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

final class NewsRepositoryImpl: NewsRepository {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchNews(page: Int, pageSize: Int) async throws -> PagedResponse<NewsItem> {
        let response: NewsResponseDTO = try await apiClient.fetch(NewsEndpoint.news(page: page, pageSize: pageSize))
        let items = try response.news.map { try NewsItemMapper.map($0) }

        return PagedResponse(
            items: items,
            totalCount: response.totalCount
        )
    }
}
