//
//  ImageLoader.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import UIKit

actor ImageLoader {
    private let cache = NSCache<NSURL, UIImage>()
    private var runningTasks: [NSURL: Task<UIImage?, Never>] = [:]
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
        cache.countLimit = 200
    }

    func image(for url: URL) async -> UIImage? {
        let key = url as NSURL

        if let cachedImage = cache.object(forKey: key) {
            return cachedImage
        }

        if let runningTask = runningTasks[key] {
            return await runningTask.value
        }

        let task = Task<UIImage?, Never> { [session] in
            defer { runningTasks[key] = nil }

            do {
                let (data, response) = try await session.data(from: url)
                guard let httpResponse = response as? HTTPURLResponse, 200...299 ~= httpResponse.statusCode else {
                    return nil
                }
                guard let image = UIImage(data: data) else {
                    return nil
                }
                cache.setObject(image, forKey: key)
                return image
            } catch {
                return nil
            }
        }

        runningTasks[key] = task
        return await task.value
    }
}
