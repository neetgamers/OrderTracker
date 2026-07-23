//
//  OrderDetailViewController.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import UIKit
import Combine

class OrderDetailViewController: UIViewController {
    
    private let viewModel: OrderDetailViewModel
    private var cancellables: Set<AnyCancellable> = []
    
    private let statusLabel = UILabel()
    private let iconImageView = UIImageView()
    
    init(viewModel: OrderDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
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

extension OrderDetailViewController {
    private func setupUI() {
        view.backgroundColor = .systemBackground
        statusLabel.font = .preferredFont(forTextStyle: .headline)
        statusLabel.textAlignment = .center
        iconImageView.contentMode = .scaleAspectFit
        
        let stack = UIStackView(arrangedSubviews: [iconImageView, statusLabel])
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        
        NSLayoutConstraint.activate([
            iconImageView.heightAnchor.constraint(equalToConstant: 100),
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.$order // Standard Combine binding
            .receive(on: DispatchQueue.main)
            .sink { [weak self] order in
                self?.title = "Order #\(order.id)"
                self?.statusLabel.text = "Status: \(order.status.rawValue)"
                self?.updateIcon(for: order.status)
            }
            .store(in: &cancellables)
    }
    
    private func updateIcon(for status: OrderStatus) {
        let iconName: String
        switch status {
        case .pending: iconName = "clock.fill"
        case .inTransit: iconName = "box.truck.fill"
        case .delivered: iconName = "checkmark.seal.fill"
        }
        iconImageView.image = UIImage(systemName: iconName)
    }
}
