//
//  AnalysisResult.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 04/08/25.
//

import Foundation

struct AnalysisResult: Identifiable, Equatable {
    let id = UUID()
    let token: String
    let tokenName: String
    let tokenSymbol: String
    let price: Double
    let volume: Double
    let marketCap: Double
    let priceChange24h: Double
    let smaShort: Double?
    let smaLong: Double?
    let rsi: Double?
    let macd: Double?
    let signalLine: Double?
    let upperBollinger: Double?
    let lowerBollinger: Double?
    let stochasticK: Double?
    let stochasticD: Double?
    let atr: Double?
    let vwap: Double?
    let support: Double?
    let resistance: Double?
    let recommendation: String
    let confidence: Int
    let riskLevel: String
    let targetPrice: Double?
    let stopLoss: Double?
    let timeframe: String
    let keyLevels: [KeyLevel]
    let marketCondition: String
    let volumeAnalysis: VolumeAnalysis
    let momentum: Double?
    let volatility: Double?
    
    static func == (lhs: AnalysisResult, rhs: AnalysisResult) -> Bool {
        lhs.id == rhs.id
    }
}
