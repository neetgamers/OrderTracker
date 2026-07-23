//
//  OrderListViewController.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import UIKit
import Combine
import SnapKit

class OrderListViewController: UIViewController {

    private let viewModel:OrderListViewModel
    private var cancellables: Set<AnyCancellable> = []
    
    private var currentOrders: [Order] = []
    
    lazy var segmentedControl: UISegmentedControl = {
        return UISegmentedControl()
    }()
    
    lazy var tableView: UITableView = {
        return UITableView()
    }()
    
    lazy var loadingIndicator: UIActivityIndicatorView = {
        return UIActivityIndicatorView(style: .large)
    }()
    
    lazy var messageLabel:UILabel = {
        return UILabel()
    }()
    
    
    init(viewModel: OrderListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.viewWillAppear()
    }
}

extension OrderListViewController {
    private func setupUI() {
        title = "My Orders"
        view.backgroundColor = .systemBackground
        
        segmentedControl.insertSegment(withTitle: "All", at: 0, animated: false)
        for (index, status) in OrderStatus.allCases.enumerated() {
            segmentedControl.insertSegment(withTitle: status.segmentName, at: index + 1, animated: false)
        }
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        
        view.addSubview(segmentedControl)
        view.addSubview(tableView)
        
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        
        [loadingIndicator, messageLabel].forEach {
            view.addSubview($0)
        }
        
        segmentedControl.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.trailing.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(segmentedControl.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        loadingIndicator.snp.makeConstraints { make in
            make.center.equalTo(tableView)
        }
        
        messageLabel.snp.makeConstraints { make in
            make.center.equalTo(tableView)
        }
    }
    
    private func bindViewModel() {
        viewModel.$viewState // Binding to standard @Published property
            .receive(on: DispatchQueue.main)
            .sink { [weak self] viewState in
                self?.render(viewState)
            }
            .store(in: &cancellables)
    }
    
    private func render(_ state: OrderListFeature.State.ViewState) {
        loadingIndicator.stopAnimating()
        tableView.isHidden = true
        messageLabel.isHidden = true
        
        switch state {
        case .idle: break
        case .loading: loadingIndicator.startAnimating()
        case .empty:
            messageLabel.text = "No Orders Found."
            messageLabel.isHidden = false
        case .error(let message):
            messageLabel.text = message
            messageLabel.isHidden = false
        case .success(let orders):
            currentOrders = orders
            tableView.isHidden = false
            tableView.reloadData()
        }
    }
    
    @objc private func filterChanged() {
        let index = segmentedControl.selectedSegmentIndex
        let filter = index == 0 ? nil : OrderStatus.allCases[index - 1]
        viewModel.filterChanged(to: filter)
    }
}

extension OrderListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { currentOrders.count }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        let order = currentOrders[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = "Order: \(order.customerName)"
        content.secondaryText = "Status: \(order.status.segmentName)"
        cell.contentConfiguration = content
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let order = currentOrders[indexPath.row]
        let detailVM = viewModel.detailViewModel(for: order)
        let detailVC = OrderDetailViewController(viewModel: detailVM)
        self.present(detailVC, animated: true)
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
