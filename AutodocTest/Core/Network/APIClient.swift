//
//  APIClient.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Foundation

final class APIClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession) {
        self.session = session

        self.decoder = .autodocDefault
    }

    func fetch<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let request = try endpoint.makeURLRequest()

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            guard 200...299 ~= httpResponse.statusCode else {
                throw NetworkError.http(statusCode: httpResponse.statusCode)
            }

            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw NetworkError.decoding(error)
            }
        } catch is CancellationError {
            throw CancellationError()
        } catch let networkError as NetworkError {
            throw networkError
        } catch {
            throw NetworkError.transport(error)
        }
    }
}

extension JSONDecoder {
    static var autodocDefault: JSONDecoder {
        JSONDecoder()
    }

    static var autodocCustomDateDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let rawValue = try container.decode(String.self)

            guard let date = DateParser.autodoc.date(from: rawValue) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Expected date string in format yyyy-MM-dd'T'HH:mm:ss"
                )
            }

            return date
        }
        return decoder
    }
}
