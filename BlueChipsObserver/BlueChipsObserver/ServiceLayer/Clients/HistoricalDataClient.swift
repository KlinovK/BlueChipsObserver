//
//  HistoricalDataClient.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

final class HistoricalDataClient {
    private let apiClient: APIClient
    
    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }
    
    func fetchHistoricalData(coinID: String, days: Int) async throws -> [Double] {
        let response: MarketChartResponse = try await apiClient.fetch(HistoricalDataEndpoint(coinID: coinID, days: days))
        return response.prices.map { $0[1] }
    }
    
    func fetchHistoricalDataWithVolume(coinID: String, days: Int) async throws -> (prices: [Double], volumes: [Double]) {
        let response: MarketChartResponse = try await apiClient.fetch(HistoricalDataEndpoint(coinID: coinID, days: days))
        return (response.prices.map { $0[1] }, response.totalVolumes.map { $0[1] })
    }
}
