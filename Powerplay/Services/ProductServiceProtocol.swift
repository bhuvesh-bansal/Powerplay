//
//  ProductServiceProtocol.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

protocol ProductServiceProtocol: AnyObject {
    func fetchProducts(page: Int, limit: Int, category: String) async throws -> ProductResponse
}
