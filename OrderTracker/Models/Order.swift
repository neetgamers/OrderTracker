//
//  Order.swift
//  OrderTracker
//
//  Created by Ray on 7/23/26.
//

import Foundation

// MARK: - Domain Models
enum OrderStatus:String, CaseIterable, Equatable, Codable {
    case pending = "PENDING"
    case inTransit = "IN_TRANSIT"
    case delivered = "DELIVERED"
    
    var segmentName:String {
        switch self {
        case .pending: return "Pending"
        case .inTransit: return "In Transit"
        case .delivered: return "Delivered"
        }
    }
}

struct Order: Identifiable, Equatable, Codable {
    let id:String
    let customerName:String
    var status: OrderStatus
    let estimatedDelivery:Date
}
