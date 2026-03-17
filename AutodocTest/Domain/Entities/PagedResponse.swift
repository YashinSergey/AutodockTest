//
//  PagedResponse.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

struct PagedResponse<Item> {
    let items: [Item]
    let totalCount: Int
}
