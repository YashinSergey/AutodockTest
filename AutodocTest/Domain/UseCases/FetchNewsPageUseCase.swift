//
//  FetchNewsPageUseCase.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

struct FetchNewsPageUseCase {
    private let repository: NewsRepository

    init(repository: NewsRepository) {
        self.repository = repository
    }

    func callAsFunction(page: Int, pageSize: Int) async throws -> PagedResponse<NewsItem> {
        try await repository.fetchNews(page: page, pageSize: pageSize)
    }
}
