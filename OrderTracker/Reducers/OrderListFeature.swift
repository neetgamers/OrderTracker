//
//  OrderListFeature.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import Foundation
import ComposableArchitecture

@Reducer
struct OrderListFeature {
    @ObservableState
    struct State: Equatable {
        var orders: [Order] = []
        var selectedFilter: OrderStatus? = nil
        var viewState: ViewState = .idle
        
        enum ViewState: Equatable {
            case idle, loading, empty, success([Order]), error(String)
        }
    }
    
    enum Action: Equatable {
        case viewWillAppear
        case ordersResponse(TaskResult<[Order]>)
        case filterChanged(OrderStatus?)
    }
    
    @Dependency(\.orderClient) var orderClient
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .viewWillAppear:
                state.viewState = .loading
                return .run { send in
                    await send(.ordersResponse(TaskResult { try await orderClient.fetchOrders() }))
                }
                
            case let .ordersResponse(.success(orders)):
                state.orders = orders
                return applyFilter(&state)
                
            case let .ordersResponse(.failure(error)):
                state.viewState = .error(error.localizedDescription)
                return .none
                
            case let .filterChanged(filter):
                state.selectedFilter = filter
                return applyFilter(&state)
            }
        }
    }
    
    private func applyFilter(_ state: inout State) -> Effect<Action> {
        let filtered = state.selectedFilter == nil
            ? state.orders
            : state.orders.filter { $0.status == state.selectedFilter }
        
        state.viewState = filtered.isEmpty ? .empty : .success(filtered)
        return .none
    }
}
