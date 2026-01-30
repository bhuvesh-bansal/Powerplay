//
//  NetworkService.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let reachability: ReachabilityChecking

    init(session: URLSession = .shared, reachability: ReachabilityChecking = ReachabilityChecker()) {
        self.session = session
        self.reachability = reachability
    }

    func fetchData(from url: URL) async throws -> Data {
        showLog(Text: "[NetworkService] Fetching: \(url.absoluteString)")
        guard reachability.isReachable else {
            showLog(Text: "[NetworkService] No internet connection")
            throw NetworkError.noConnection
        }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            showLog(Text: "[NetworkService] Invalid response")
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            showLog(Text: "[NetworkService] Server error: \(httpResponse.statusCode)")
            throw NetworkError.serverError(httpResponse.statusCode)
        }

        showLog(Text: "[NetworkService] Success: \(httpResponse.statusCode), data size: \(data.count)")
        return data
    }
}
