//
//  NewsRepository.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

protocol NewsRepository {
    func fetchNews(page: Int, pageSize: Int) async throws -> PagedResponse<NewsItem>
}
