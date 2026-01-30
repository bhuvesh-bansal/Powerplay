//
//  ImageLoader.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import UIKit

protocol ImageLoading {
    func loadImage(from urlString: String?) async -> UIImage?
}

final class ImageLoader: ImageLoading {
    private let session: URLSession
    private var cache: NSCache<NSString, UIImage> = {
        let c = NSCache<NSString, UIImage>()
        c.countLimit = 50
        return c
    }()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func loadImage(from urlString: String?) async -> UIImage? {
        guard let urlString = urlString, let url = URL(string: urlString) else { return nil }
        let key = urlString as NSString
        if let cached = cache.object(forKey: key) {
            showLog(Text: "[ImageLoader] Cache hit")
            return cached
        }
        do {
            let (data, _) = try await session.data(from: url)
            guard let image = UIImage(data: data) else { return nil }
            cache.setObject(image, forKey: key)
            return image
        } catch {
            // Expected when URLs don't serve images (e.g. fake API) or task is cancelled on cell reuse
            return nil
        }
    }
}
