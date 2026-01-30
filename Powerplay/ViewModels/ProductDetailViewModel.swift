//
//  ProductDetailViewModel.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import Foundation

final class ProductDetailViewModel {
    let product: Product

    init(product: Product) {
        self.product = product
    }

    var title: String { product.title }
    var priceText: String { String(format: "$%.2f", product.price) }
    var descriptionText: String { product.description }
    var category: String { product.category }
    var imageURL: String? { product.image }
    var brand: String? { product.brand }
    var stock: String? {
        guard let s = product.stock else { return nil }
        return "\(s) in stock"
    }
    var ratingText: String? {
        guard let r = product.rating else { return nil }
        return String(format: "%.1f ★ (%d reviews)", r.rate, r.count)
    }
}
