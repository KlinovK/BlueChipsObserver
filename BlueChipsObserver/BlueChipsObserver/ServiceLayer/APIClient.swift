//
//  APIClient.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

final class APIClient {
    private let session: HTTPSession
    private let urlBuilder: URLBuilder
    private let responseHandler: APIResponseHandler
    private let rateLimiter: RateLimiting
    
    init(
        session: HTTPSession = {
            let configuration = URLSessionConfiguration.default
            configuration.timeoutIntervalForRequest = 30
            configuration.timeoutIntervalForResource = 60
            return URLSession(configuration: configuration)
        }(),
        urlBuilder: URLBuilder = URLBuilder(),
        responseHandler: APIResponseHandler = APIResponseHandler(),
        rateLimiter: RateLimiting = APIRateLimiter()
    ) {
        self.session = session
        self.urlBuilder = urlBuilder
        self.responseHandler = responseHandler
        self.rateLimiter = rateLimiter
    }
    
    func fetch<T: Decodable>(_ endpoint: APIEndpoint, retries: Int = 2) async throws -> T {
        var lastError: Error?
        for attempt in 1...retries {
            do {
                await rateLimiter.waitIfNeeded()
                let url = urlBuilder.endpoint(endpoint.path, params: endpoint.params)
                let (data, response) = try await session.data(from: url)
                try responseHandler.handle(response)
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                lastError = error
                if attempt < retries, case APIError.rateLimitExceeded = error {
                    try await Task.sleep(nanoseconds: UInt64(5_000_000_000))
                } else if attempt < retries, case APIError.serverError = error {
                    try await Task.sleep(nanoseconds: UInt64(2_000_000_000)) 
                } else {
                    throw error
                }
            }
        }
        throw lastError ?? APIError.invalidResponse
    }
}

