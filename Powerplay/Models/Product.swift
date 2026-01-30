//
//  Product.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

struct Product: Codable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let brand: String?
    let stock: Int?
    let image: String?
    let specs: ProductSpecs?
    let rating: ProductRating?
}

struct ProductSpecs: Codable {
    let color: String?
    let weight: String?
    let storage: String?
    let battery: String?
    let waterproof: Bool?
}

struct ProductRating: Codable {
    let rate: Double
    let count: Int
}

struct ProductResponse: Codable {
    let data: [Product]
    let pagination: Pagination
}

struct Pagination: Codable {
    let page: Int
    let limit: Int
    let total: Int
    let nextPage: Int?

    var hasMorePages: Bool {
        if let next = nextPage {
            return next > 0
        }
        return (page * limit) < total
    }

    var nextPageIndex: Int? {
        if let next = nextPage {
            return next > 0 ? next : nil
        }
        let next = page + 1
        return (next * limit) <= total ? next : nil
    }
}
