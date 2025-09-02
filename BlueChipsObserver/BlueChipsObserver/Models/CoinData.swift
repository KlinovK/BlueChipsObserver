//
//  CoinData.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 04/08/25.
//

import Foundation

struct CoinData: Codable, Identifiable {
    let id: String
    let symbol: String
    let name: String
    let currentPrice: Double
    let totalVolume: Double
    let priceChangePercentage24h: Double
    let marketCap: Double
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name
        case currentPrice = "current_price"
        case totalVolume = "total_volume"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case marketCap = "market_cap"
    }
}
