//
//  OrderDetailViewModel.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import Foundation
import Combine
import ComposableArchitecture

final class OrderDetailViewModel {
    private let store: StoreOf<OrderDetailFeature>
    private var observationToken: ObserveToken?
    
    @Published private(set) var order:Order
    
    init(store: StoreOf<OrderDetailFeature>) {
        self.store = store
        self.order = store.order
        
        self.observationToken = observe { [weak self] in
            guard let self else { return }
            self.order = self.store.order
        }
    }
    
    func viewWillAppear() {
        store.send(.viewWillAppear)
    }
}
