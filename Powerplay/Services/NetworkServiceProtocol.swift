//
//  NetworkServiceProtocol.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case noConnection
    case serverError(Int)
    case invalidResponse
    case decodingError(Error)
}

protocol NetworkServiceProtocol: AnyObject {
    func fetchData(from url: URL) async throws -> Data
}
