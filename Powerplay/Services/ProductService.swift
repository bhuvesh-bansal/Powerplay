//
//  ProductService.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

enum ProductServiceError: Error {
    case invalidURL
    case decodingFailed(Error)
    case network(NetworkError)
}

final class ProductService: ProductServiceProtocol {
    private let networkService: NetworkServiceProtocol
    private let baseURL = "https://fakeapi.net/products"

    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
    }

    func fetchProducts(page: Int, limit: Int, category: String) async throws -> ProductResponse {
        showLog(Text: "[ProductService] fetchProducts page=\(page) limit=\(limit) category=\(category)")
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "category", value: category)
        ]

        guard let url = components?.url else {
            showLog(Text: "[ProductService] Invalid URL")
            throw ProductServiceError.invalidURL
        }

        do {
            let data = try await networkService.fetchData(from: url)
            let decoder = JSONDecoder()
            let response = try decoder.decode(ProductResponse.self, from: data)
            showLog(Text: "[ProductService] Success: \(response.data.count) products, total=\(response.pagination.total)")
            return response
        } catch let error as NetworkError {
            showLog(Text: "[ProductService] Network error: \(error)")
            throw ProductServiceError.network(error)
        } catch {
            showLog(Text: "[ProductService] Decoding failed: \(error.localizedDescription)")
            throw ProductServiceError.decodingFailed(error)
        }
    }
}
