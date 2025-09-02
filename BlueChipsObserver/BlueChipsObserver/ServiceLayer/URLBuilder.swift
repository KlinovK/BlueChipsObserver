//
//  URLBuilder.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

struct URLBuilder {
    private let baseURL: String
    
    init(baseURL: String = "https://api.coingecko.com/api/v3") {
        self.baseURL = baseURL
    }
    
    func endpoint(_ path: String, params: [String: String]) -> URL {
        var components = URLComponents(string: baseURL + path)!
        components.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        return components.url!
    }
}
