//
//  HistoricalDataEndpoint.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

struct HistoricalDataEndpoint: APIEndpoint {
    let path: String
    let params: [String: String]
    
    init(coinID: String, days: Int) {
        self.path = "/coins/\(coinID)/market_chart"
        self.params = [
            "vs_currency": "usd",
            "days": "\(days)",
            "interval": "daily"
        ]
    }
}
