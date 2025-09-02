//
//  RecommendationResult.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 29/08/25.
//

import Foundation

struct RecommendationResult {
    let action: String
    let confidence: Int
    let riskLevel: String
    let targetPrice: Double?
    let stopLoss: Double?
}
