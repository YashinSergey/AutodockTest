//
//  NewsEndpoint.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

enum NewsEndpoint: Endpoint {
    case news(page: Int, pageSize: Int)

    var host: String { "webapi.autodoc.ru" }

    var path: String {
        switch self {
        case let .news(page, pageSize):
            return "/api/news/\(page)/\(pageSize)"
        }
    }
}
