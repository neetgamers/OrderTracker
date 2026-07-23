//
//  OrderTrackerTests.swift
//  OrderTrackerTests
//
//  Created by Ray on 7/23/26.
//

import XCTest
import ComposableArchitecture
@testable import OrderTracker

@MainActor
final class OrderListFeatureTests:XCTestCase {
    func testFetchOrders_Success() async {
            let mockOrders = [
                Order(id: "1", customerName: "Alice", status: .pending, estimatedDelivery: Date())
            ]
            
            let store = TestStore(initialState: OrderListFeature.State()) {
                OrderListFeature()
            } withDependencies: {
                $0.orderClient.fetchOrders = { mockOrders }
            }
            
            await store.send(.viewWillAppear) {
                $0.viewState = .loading
            }
            
            await store.receive(\.ordersResponse.success) {
                $0.orders = mockOrders
                $0.viewState = .success(mockOrders)
            }
        }
}

@MainActor
final class OrderClientTest: XCTestCase {
    func testLiveValue_DecodeJSON() async throws {
        let orders = try await OrderClient.liveValue.fetchOrders()
        XCTAssertEqual(orders.count, 2)
        let firstOrder = orders[0]
        XCTAssertEqual(firstOrder.id, "1")
        XCTAssertEqual(firstOrder.status, .pending)
        
        let calendar = Calendar(identifier: .gregorian)
        var components = calendar.dateComponents(in: TimeZone(abbreviation: "UTC")!, from: firstOrder.estimatedDelivery)
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 7)
    }
}
