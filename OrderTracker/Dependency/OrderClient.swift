//
//  OrderClient.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import Foundation
import ComposableArchitecture

struct OrderClient {
    var fetchOrders: @Sendable () async throws -> [Order]
    var streamOrderStatus: @Sendable (String) -> AsyncStream<OrderStatus>
}

extension OrderClient:DependencyKey {
    static let liveValue = OrderClient {
        guard let url = Bundle.main.url(forResource: "data", withExtension: "json") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        try await Task.sleep(nanoseconds: 10_000_000_000)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode([Order].self, from: data)
    } streamOrderStatus: { _ in
        AsyncStream { continuation in
            /// This will make the status of the order status every 2 secs
            /// NOTE: This is a good way to implement specially if it is using a SSE (Server-Side Event) or Websocket
            Task {
                for state in OrderStatus.allCases {
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    continuation.yield(state)
                }
                continuation.finish()
            }
        }
    }
    
    static let testValue = OrderClient(
        fetchOrders: { [] },
        streamOrderStatus: { _ in AsyncStream { $0.finish() } }
    )
}

extension DependencyValues {
    var orderClient: OrderClient {
        get { self[OrderClient.self] }
        set { self[OrderClient.self] = newValue }
    }
}
