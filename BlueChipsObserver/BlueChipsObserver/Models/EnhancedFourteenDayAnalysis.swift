//
//  EnhancedFourteenDayAnalysis.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 29/08/25.
//

import Foundation

struct EnhancedFourteenDayAnalysis {
    let sma6: Double?
    let sma14: Double?
    let rsi: Double?
    let macd: Double?
    let signalLine: Double?
    let upperBollinger: Double?
    let lowerBollinger: Double?
    let stochasticK: Double?
    let stochasticD: Double?
    let atr: Double?
    let vwap: Double?
    let weeklySupport: Double?
    let weeklyResistance: Double?
    let momentum: Double?
    let volatility: Double?
    let recommendation: String
    let confidence: Int
    let riskLevel: String
    let targetPrice: Double?
    let stopLoss: Double?
    let timeframe: String
    let keyLevels: [KeyLevel]
    let marketCondition: String
    let volumeAnalysis: VolumeAnalysis
    
    static func insufficientData() -> EnhancedFourteenDayAnalysis {
        return EnhancedFourteenDayAnalysis(
            sma6: nil, sma14: nil, rsi: nil, macd: nil, signalLine: nil,
            upperBollinger: nil, lowerBollinger: nil, stochasticK: nil, stochasticD: nil,
            atr: nil, vwap: nil, weeklySupport: nil, weeklyResistance: nil,
            momentum: nil, volatility: nil,
            recommendation: "HOLD - Insufficient data for 14-day analysis",
            confidence: 0, riskLevel: "Unknown", targetPrice: nil, stopLoss: nil,
            timeframe: "14-Day Short Term", keyLevels: [], marketCondition: "Unknown",
            volumeAnalysis: VolumeAnalysis(trend: "Unknown", strength: "Low", divergence: false)
        )
    }
}
