//
//  CoinDataEndpoint.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

struct CoinDataEndpoint: APIEndpoint {
    let path = "/coins/markets"
    let params = [
        "vs_currency": "usd",
        "ids": "bitcoin,ethereum",
        "order": "market_cap_desc",
        "per_page": "10",
        "page": "1",
        "sparkline": "false",
        "price_change_percentage": "24h"
    ]
}
