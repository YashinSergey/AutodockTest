//
//  Error+UserMessage.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

extension Error {
    var userMessage: String {
        if let localizedError = self as? LocalizedError, let description = localizedError.errorDescription {
            return description
        }

        return "Что-то пошло не так. Попробуйте снова."
    }
}
