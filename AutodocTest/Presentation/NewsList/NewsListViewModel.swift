//
//  NewsListViewModel.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import Combine
import Foundation

final class NewsListViewModel {
    enum ViewState: Equatable {
        case idle
        case initialLoading
        case loaded
        case empty
        case error(String)
    }

    @Published private(set) var state: ViewState = .idle
    @Published private(set) var items: [NewsItem] = []
    @Published private(set) var isPaginationLoading = false
    @Published private(set) var paginationErrorMessage: String?

    private let fetchNewsPage: FetchNewsPageUseCase
    private let pageSize = 15

    private var currentPage = 0
    private var totalCount = 0
    private var isLoading = false
    private var canLoadMore = true
    private var currentTask: Task<Void, Never>?

    init(fetchNewsPage: FetchNewsPageUseCase) {
        self.fetchNewsPage = fetchNewsPage
    }

    deinit {
        currentTask?.cancel()
    }

    func loadInitialIfNeeded() {
        guard state == .idle else { return }
        loadInitial()
    }

    func loadInitial() {
        loadPage(reset: true)
    }

    func retryPagination() {
        guard canLoadMore else { return }
        loadPage(reset: false)
    }

    func loadNextPageIfNeeded(currentItem: NewsItem?) {
        guard canLoadMore, !isLoading else { return }
        guard let currentItem else {
            loadPage(reset: false)
            return
        }

        let thresholdIndex = max(items.count - 5, 0)
        guard let currentIndex = items.firstIndex(of: currentItem), currentIndex >= thresholdIndex else {
            return
        }

        loadPage(reset: false)
    }

    private func loadPage(reset: Bool) {
        guard !isLoading else { return }

        if reset {
            currentTask?.cancel()
            currentPage = 0
            totalCount = 0
            canLoadMore = true
            paginationErrorMessage = nil
            items = []
            state = .initialLoading
        } else if !canLoadMore {
            return
        }

        let nextPage = reset ? 1 : currentPage + 1
        isLoading = true
        isPaginationLoading = !reset
        paginationErrorMessage = nil

        currentTask = Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await fetchNewsPage(page: nextPage, pageSize: pageSize)
                guard !Task.isCancelled else { return }

                await MainActor.run {
                    self.currentPage = nextPage
                    self.totalCount = response.totalCount
                    self.items = self.merge(existing: reset ? [] : self.items, with: response.items)
                    self.canLoadMore = self.items.count < self.totalCount && response.items.count == self.pageSize
                    self.state = self.items.isEmpty ? .empty : .loaded
                    self.isLoading = false
                    self.isPaginationLoading = false
                }
            } catch is CancellationError {
                await MainActor.run {
                    self.isLoading = false
                    self.isPaginationLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.isPaginationLoading = false

                    if reset {
                        self.state = .error(error.userMessage)
                    } else {
                        self.paginationErrorMessage = error.userMessage
                    }
                }
            }
        }
    }

    private func merge(existing: [NewsItem], with newItems: [NewsItem]) -> [NewsItem] {
        var seen = Set(existing.map(\.id))
        var result = existing

        for item in newItems where !seen.contains(item.id) {
            result.append(item)
            seen.insert(item.id)
        }

        return result
    }
}
