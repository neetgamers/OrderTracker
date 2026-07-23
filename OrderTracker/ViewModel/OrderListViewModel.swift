//
//  OrderListViewModel.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import Foundation
import Combine
import ComposableArchitecture

final class OrderListViewModel {
    private let store: StoreOf<OrderListFeature>
    private var observationToken:ObserveToken?
    
    
    @Published private (set) var viewState: OrderListFeature.State.ViewState = .idle
    
    init(store: StoreOf<OrderListFeature> = Store(initialState: OrderListFeature.State()) { OrderListFeature() }) {
        self.store = store
        
        self.observationToken = observe { [weak self] in
            guard let self else { return }
            self.viewState = self.store.viewState
        }
    }
    
    func viewWillAppear() {
        store.send(.viewWillAppear)
    }
    
    func filterChanged(to status: OrderStatus?) {
        store.send(.filterChanged(status))
    }
    
    // Navigation Factory
    func detailViewModel(for order: Order) -> OrderDetailViewModel {
        let detailStore = Store(initialState: OrderDetailFeature.State(order: order)) {
            OrderDetailFeature()
        }
        return OrderDetailViewModel(store: detailStore)
    }
}
