//
//  CoinDataClient.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

final class CoinDataClient {
    private let apiClient: APIClient
    
    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }
    
    func fetchCoinData() async throws -> [CoinData] {
        try await apiClient.fetch(CoinDataEndpoint())
    }
}
