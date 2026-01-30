//
//  ProductListViewController.swift
//  Powerplay
//
//  Created by Bhuvesh Bansal on 30/01/26.
//

import UIKit

final class ProductListViewController: UIViewController {
    private let viewModel: ProductListViewModel
    private let imageLoader: ImageLoading

    private let tableView: UITableView = {
        let t = UITableView(frame: .zero, style: .plain)
        t.translatesAutoresizingMaskIntoConstraints = false
        t.rowHeight = UITableView.automaticDimension
        t.estimatedRowHeight = 120
        t.tableFooterView = UIView()
        return t
    }()

    private let loadingView = LoadingView()
    private let errorView = ErrorView()
    private let emptyStateView = EmptyStateView()

    private let loadingFooter: UIActivityIndicatorView = {
        let v = UIActivityIndicatorView(style: .medium)
        v.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 44)
        return v
    }()

    init(viewModel: ProductListViewModel = ProductListViewModel(), imageLoader: ImageLoading = ImageLoader()) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
        viewModel.delegate = self
    }

    required init?(coder: NSCoder) {
        self.viewModel = ProductListViewModel()
        self.imageLoader = ImageLoader()
        super.init(coder: coder)
        viewModel.delegate = self
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        showLog(Text: "[ProductListVC] viewDidLoad")
        title = "Products"
        view.backgroundColor = .systemBackground
        setupTableView()
        setupOverlayViews()
        viewModel.loadFirstPage()
    }

    private func setupTableView() {
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ProductTableViewCell.self, forCellReuseIdentifier: ProductTableViewCell.reuseIdentifier)
    }

    private func setupOverlayViews() {
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        errorView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingView)
        view.addSubview(errorView)
        view.addSubview(emptyStateView)
        errorView.delegate = self
        NSLayoutConstraint.activate([
            loadingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            loadingView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        loadingView.isHidden = true
        errorView.isHidden = true
        emptyStateView.isHidden = true
    }

    private func updateUI(for state: ProductListState) {
        showLog(Text: "[ProductListVC] updateUI state=\(state)")
        switch state {
        case .idle:
            loadingView.stopAnimating()
            errorView.isHidden = true
            emptyStateView.isHidden = true
        case .loading:
            loadingView.startAnimating()
            errorView.isHidden = true
            emptyStateView.isHidden = true
        case .loaded, .loadingMore:
            loadingView.stopAnimating()
            errorView.isHidden = true
            emptyStateView.isHidden = true
            tableView.reloadData()
            if case .loadingMore = state {
                tableView.tableFooterView = loadingFooter
                loadingFooter.startAnimating()
            } else {
                tableView.tableFooterView = UIView()
                loadingFooter.stopAnimating()
            }
        case .error(let message):
            loadingView.stopAnimating()
            errorView.message = message
            errorView.isHidden = false
            emptyStateView.isHidden = true
            tableView.tableFooterView = UIView()
        case .noData:
            loadingView.stopAnimating()
            errorView.isHidden = true
            emptyStateView.isHidden = false
            tableView.tableFooterView = UIView()
        }
    }

    private func appendRows(at indices: [Int]) {
        showLog(Text: "[ProductListVC] appendRows count=\(indices.count) indices=\(indices)")
        tableView.tableFooterView = UIView()
        loadingFooter.stopAnimating()
        let indexPaths = indices.map { IndexPath(row: $0, section: 0) }
        tableView.insertRows(at: indexPaths, with: .automatic)
    }
}

extension ProductListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.productCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.reuseIdentifier, for: indexPath) as! ProductTableViewCell
        if let product = viewModel.product(at: indexPath.row) {
            cell.configure(with: product, imageLoader: imageLoader)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let product = viewModel.product(at: indexPath.row) else { return }
        showLog(Text: "[ProductListVC] Selected product: \(product.title) id=\(product.id)")
        let detailVM = ProductDetailViewModel(product: product)
        let detailVC = ProductDetailViewController(viewModel: detailVM)
        navigationController?.pushViewController(detailVC, animated: true)
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if viewModel.shouldLoadMore(currentIndex: indexPath.row) {
            viewModel.loadNextPage()
        }
    }
}

extension ProductListViewController: ProductListViewModelDelegate {
    func productListViewModel(_ viewModel: ProductListViewModel, didUpdateState state: ProductListState) {
        updateUI(for: state)
    }

    func productListViewModel(_ viewModel: ProductListViewModel, didAppendProductsAt indices: [Int]) {
        appendRows(at: indices)
    }
}

extension ProductListViewController: ErrorViewDelegate {
    func errorViewDidTapRetry(_ errorView: ErrorView) {
        viewModel.retry()
    }
}
