//
//  MarketData.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

struct MarketData: Codable {
    let currentPrice: PriceData
    let marketCap: PriceData
    let totalVolume: PriceData
    let high24h: PriceData
    let low24h: PriceData
    let priceChangePercentage24h: Double?
    let priceChangePercentage7d: Double?
    let priceChangePercentage30d: Double?
    let marketCapRank: Int?
    let circulatingSupply: Double?
    let totalSupply: Double?
    let maxSupply: Double?
    let ath: PriceData
    let atl: PriceData
    
    enum CodingKeys: String, CodingKey {
        case currentPrice = "current_price"
        case marketCap = "market_cap"
        case totalVolume = "total_volume"
        case high24h = "high_24h"
        case low24h = "low_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case priceChangePercentage7d = "price_change_percentage_7d"
        case priceChangePercentage30d = "price_change_percentage_30d"
        case marketCapRank = "market_cap_rank"
        case circulatingSupply = "circulating_supply"
        case totalSupply = "total_supply"
        case maxSupply = "max_supply"
        case ath, atl
    }
}

struct PriceData: Codable {
    let usd: Double?
}
