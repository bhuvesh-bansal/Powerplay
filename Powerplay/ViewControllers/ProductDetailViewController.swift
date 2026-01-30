//
//  ProductDetailViewController.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import UIKit

final class ProductDetailViewController: UIViewController {
    private let viewModel: ProductDetailViewModel
    private let imageLoader: ImageLoading

    private let scrollView: UIScrollView = {
        let s = UIScrollView()
        s.translatesAutoresizingMaskIntoConstraints = false
        s.alwaysBounceVertical = true
        return s
    }()

    private let contentStack: UIStackView = {
        let s = UIStackView()
        s.translatesAutoresizingMaskIntoConstraints = false
        s.axis = .vertical
        s.spacing = 16
        s.alignment = .fill
        return s
    }()

    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = .systemGray6
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 22, weight: .bold)
        l.numberOfLines = 0
        return l
    }()

    private let priceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 20, weight: .semibold)
        l.textColor = .systemGreen
        return l
    }()

    private let categoryLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14, weight: .medium)
        l.textColor = .systemBlue
        return l
    }()

    private let descriptionLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 16, weight: .regular)
        l.numberOfLines = 0
        l.textColor = .secondaryLabel
        return l
    }()

    private let extraStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = 8
        return s
    }()

    init(viewModel: ProductDetailViewModel, imageLoader: ImageLoading = ImageLoader()) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        bindViewModel()
        loadImage()
    }

    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.addArrangedSubview(productImageView)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(priceLabel)
        contentStack.addArrangedSubview(categoryLabel)
        contentStack.addArrangedSubview(descriptionLabel)
        contentStack.addArrangedSubview(extraStack)

        productImageView.heightAnchor.constraint(equalToConstant: 220).isActive = true

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor, constant: -40)
        ])
    }

    private func bindViewModel() {
        title = viewModel.title
        titleLabel.text = viewModel.title
        priceLabel.text = viewModel.priceText
        categoryLabel.text = viewModel.category
        descriptionLabel.text = viewModel.descriptionText
        if let brand = viewModel.brand {
            let l = UILabel()
            l.font = .systemFont(ofSize: 15, weight: .regular)
            l.text = "Brand: \(brand)"
            l.textColor = .secondaryLabel
            extraStack.addArrangedSubview(l)
        }
        if let stock = viewModel.stock {
            let l = UILabel()
            l.font = .systemFont(ofSize: 15, weight: .regular)
            l.text = stock
            l.textColor = .secondaryLabel
            extraStack.addArrangedSubview(l)
        }
        if let rating = viewModel.ratingText {
            let l = UILabel()
            l.font = .systemFont(ofSize: 15, weight: .regular)
            l.text = rating
            l.textColor = .secondaryLabel
            extraStack.addArrangedSubview(l)
        }
    }

    private static var placeholderImage: UIImage? {
        let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .light)
        return UIImage(systemName: "photo", withConfiguration: config)?
            .withTintColor(.systemGray3, renderingMode: .alwaysOriginal)
    }

    private func loadImage() {
        productImageView.image = Self.placeholderImage
        guard let urlString = viewModel.imageURL else { return }
        Task {
            let image = await imageLoader.loadImage(from: urlString)
            await MainActor.run {
                productImageView.image = image ?? Self.placeholderImage
            }
        }
    }
}
