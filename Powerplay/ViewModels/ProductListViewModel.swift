//
//  ProductListViewModel.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

enum ProductListState {
    case idle
    case loading
    case loaded
    case loadingMore
    case error(String)
    case noData
}

protocol ProductListViewModelDelegate: AnyObject {
    func productListViewModel(_ viewModel: ProductListViewModel, didUpdateState state: ProductListState)
    func productListViewModel(_ viewModel: ProductListViewModel, didAppendProductsAt indices: [Int])
}

final class ProductListViewModel {
    private let productService: ProductServiceProtocol
    private let pageLimit = 10
    private let category = "electronics"

    private(set) var products: [Product] = []
    private var currentPage: Int = 0
    private var totalItems: Int = 0
    private var hasMorePages: Bool = true
    private var isLoading: Bool = false

    private(set) var state: ProductListState = .idle {
        didSet {
            delegate?.productListViewModel(self, didUpdateState: state)
        }
    }

    weak var delegate: ProductListViewModelDelegate?

    init(productService: ProductServiceProtocol = ProductService()) {
        self.productService = productService
    }

    var productCount: Int {
        products.count
    }

    func product(at index: Int) -> Product? {
        guard index >= 0, index < products.count else { return nil }
        return products[index]
    }

    func loadFirstPage() {
        guard !isLoading else {
            showLog(Text: "[ProductListVM] loadFirstPage ignored (already loading)")
            return
        }
        showLog(Text: "[ProductListVM] loadFirstPage started")
        isLoading = true
        currentPage = 0
        hasMorePages = true
        state = .loading
        Task {
            await fetchPage(0, isRefresh: true)
        }
    }

    func loadNextPage() {
        guard !isLoading, hasMorePages else {
            showLog(Text: "[ProductListVM] loadNextPage ignored (loading=\(isLoading) hasMore=\(hasMorePages))")
            return
        }
        showLog(Text: "[ProductListVM] loadNextPage started, currentPage=\(currentPage)")
        isLoading = true
        state = .loadingMore
        let pageToLoad = currentPage
        Task {
            await fetchPage(pageToLoad, isRefresh: false)
        }
    }

    func retry() {
        showLog(Text: "[ProductListVM] retry")
        loadFirstPage()
    }

    func shouldLoadMore(currentIndex: Int) -> Bool {
        guard hasMorePages, !isLoading else { return false }
        return currentIndex >= products.count - 2
    }

    private func fetchPage(_ page: Int, isRefresh: Bool) async {
        do {
            let response = try await productService.fetchProducts(page: page, limit: pageLimit, category: category)
            await MainActor.run {
                isLoading = false
                totalItems = response.pagination.total
                let nextPageFromApi = response.pagination.nextPage
                currentPage = (nextPageFromApi != nil && nextPageFromApi! > 0) ? nextPageFromApi! : (page + 1)

                if isRefresh {
                    products = response.data
                } else {
                    let start = products.count
                    products.append(contentsOf: response.data)
                    let indices = (start..<products.count).map { $0 }
                    if !indices.isEmpty {
                        delegate?.productListViewModel(self, didAppendProductsAt: indices)
                    }
                }
                // More pages only if we have fewer items than total
                hasMorePages = products.count < totalItems
                // API returned empty page (e.g. only has data for page 0,1) → stop requesting
                if !isRefresh && response.data.isEmpty {
                    hasMorePages = false
                }

                if isRefresh {
                    showLog(Text: "[ProductListVM] First page loaded: \(products.count) products, total=\(totalItems), hasMore=\(hasMorePages)")
                    if products.isEmpty {
                        state = .noData
                    } else {
                        state = .loaded
                    }
                } else {
                    showLog(Text: "[ProductListVM] Page \(page) appended: +\(response.data.count) products, total rows=\(products.count), hasMore=\(hasMorePages)")
                    state = .loaded
                }
            }
        } catch {
            await MainActor.run {
                isLoading = false
                showLog(Text: "[ProductListVM] fetchPage failed: \(error.localizedDescription)")
                let message: String
                if case ProductServiceError.network(let netError) = error, case NetworkError.noConnection = netError {
                    message = "No internet connection. Please check your network and try again."
                } else {
                    message = "Something went wrong. Please try again."
                }
                if isRefresh {
                    state = .error(message)
                } else {
                    state = .loaded
                }
            }
        }
    }
}
