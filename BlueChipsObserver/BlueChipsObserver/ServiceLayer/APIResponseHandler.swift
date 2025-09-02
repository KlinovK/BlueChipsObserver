//
//  APIResponseHandler.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

struct APIResponseHandler {
    func handle(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        switch httpResponse.statusCode {
        case 200...299:
            break
        case 429:
            throw APIError.rateLimitExceeded
        case 400...499:
            throw APIError.invalidResponse
        case 500...599:
            throw APIError.serverError(httpResponse.statusCode)
        default:
            throw APIError.invalidResponse
        }
    }
}
