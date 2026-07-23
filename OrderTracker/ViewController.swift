//
//  ViewController.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import UIKit

class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        let orderList = OrderListViewController(viewModel: OrderListViewModel())
        orderList.modalPresentationStyle = .fullScreen
        orderList.modalTransitionStyle = .coverVertical
        self.present(orderList, animated: false)
    }
}

