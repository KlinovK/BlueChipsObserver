//
//  APIRateLimiter.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

protocol RateLimiting {
    func waitIfNeeded() async
}

class APIRateLimiter: RateLimiting {
    private let maxRequestsPerMinute: Int = 50
    private var requestTimestamps: [Date] = []
    
    func waitIfNeeded() async {
        let now = Date()
        requestTimestamps = requestTimestamps.filter { now.timeIntervalSince($0) < 60 }
        if requestTimestamps.count >= maxRequestsPerMinute {
            let oldestRequest = requestTimestamps.first!
            let waitTime = 60 - now.timeIntervalSince(oldestRequest)
            if waitTime > 0 {
                try? await Task.sleep(nanoseconds: UInt64(waitTime * 1_000_000_000))
            }
        } else {
            requestTimestamps.append(now)
        }
    }
}
