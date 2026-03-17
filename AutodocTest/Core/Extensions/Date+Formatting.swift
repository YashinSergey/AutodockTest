//
//  Date+Formatting.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

extension DateFormatter {
    static let newsDisplay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }()
}

extension Date {
    var newsDisplayString: String {
        DateFormatter.newsDisplay.string(from: self)
    }
}
