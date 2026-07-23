//
//  OrderDetailFeature.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import Foundation
import ComposableArchitecture

@Reducer
struct OrderDetailFeature {
    @ObservableState
    struct State: Equatable {
        var order: Order
    }
    enum Action: Equatable {
        case viewWillAppear
        case statusUpdated(OrderStatus)
    }
    
    @Dependency(\.orderClient) var orderClient
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .viewWillAppear:
                let id = state.order.id
                return .run { send in
                    for await newStatus in await orderClient.streamOrderStatus(id) {
                        await send(.statusUpdated(newStatus))
                    }
                }
            case let .statusUpdated(newStatus):
                state.order.status = newStatus
                return .none
            }
        }
    }
}
