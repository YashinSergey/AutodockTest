//
//  DateParser.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

struct DateParser {
    private let formatter: DateFormatter

    init(
        format: String,
        locale: Locale = Locale(identifier: "en_US_POSIX"),
        timezone: TimeZone = TimeZone(secondsFromGMT: 0) ?? .current
    ) {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timezone
        formatter.dateFormat = format
        self.formatter = formatter
    }

    func date(from string: String) -> Date? {
        formatter.date(from: string)
    }
}

extension DateParser {
    static let autodoc = DateParser(format: "yyyy-MM-dd'T'HH:mm:ss")
}
