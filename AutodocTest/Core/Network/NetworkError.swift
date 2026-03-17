//
//  NetworkError.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case http(statusCode: Int)
    case decoding(Error)
    case transport(Error)
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Не удалось сформировать адрес запроса."
        case .invalidResponse:
            return "Сервер вернул некорректный ответ."
        case .http(let statusCode):
            return "Ошибка сервера (\(statusCode))."
        case .decoding:
            return "Не удалось обработать данные сервера."
        case .transport:
            return "Проверьте подключение к интернету и попробуйте снова."
        }
    }
}
