//
//  NewsItem.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

struct NewsItem: Hashable, Identifiable {
    let id: Int
    let title: String
    let description: String
    let publishedDate: Date
    let url: String
    let fullURL: URL?
    let titleImageURL: URL?
    let categoryType: String
}
