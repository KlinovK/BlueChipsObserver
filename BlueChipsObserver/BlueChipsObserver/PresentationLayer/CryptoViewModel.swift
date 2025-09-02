//
//  CryptoViewModel.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Combine
import Foundation

class CryptoViewModel: ObservableObject {
    @Published var coins: [String: CoinData] = [:]
    @Published var analysisResult: AnalysisResult?
    @Published var isLoading = false
    @Published var error: String?
    
    let coinDataClient = CoinDataClient()
    let historicalDataClient = HistoricalDataClient()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        startAutoRefresh()
    }
    
    // MARK: - Public Methods
    
    func fetchCoins() async {
        await MainActor.run { isLoading = true }
        
        do {
            let coinData = try await coinDataClient.fetchCoinData()
            await MainActor.run {
                self.coins = Dictionary(uniqueKeysWithValues: coinData.map { ($0.id, $0) })
                self.isLoading = false
                self.error = nil
            }
        } catch {
            await MainActor.run {
                self.error = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    func analyzeToken(_ tokenID: String) async {
        guard let coin = coins[tokenID] else { return }
        
        await MainActor.run { isLoading = true }
        
        do {
            let prices = try await historicalDataClient.fetchHistoricalData(coinID: tokenID, days: 50)
            let volumes = try await historicalDataClient.fetchHistoricalDataWithVolume(coinID: tokenID, days: 50)
            let analysis = calculateEnhancedFourteenDayStrategy(prices: prices, volumes: volumes.volumes)
            
            await MainActor.run {
                self.analysisResult = AnalysisResult(
                    token: tokenID,
                    tokenName: coin.name,
                    tokenSymbol: coin.symbol,
                    price: coin.currentPrice,
                    volume: coin.totalVolume,
                    marketCap: coin.marketCap,
                    priceChange24h: coin.priceChangePercentage24h,
                    smaShort: analysis.sma6,
                    smaLong: analysis.sma14,
                    rsi: analysis.rsi,
                    macd: analysis.macd,
                    signalLine: analysis.signalLine,
                    upperBollinger: analysis.upperBollinger,
                    lowerBollinger: analysis.lowerBollinger,
                    stochasticK: analysis.stochasticK,
                    stochasticD: analysis.stochasticD,
                    atr: analysis.atr,
                    vwap: analysis.vwap,
                    support: analysis.weeklySupport,
                    resistance: analysis.weeklyResistance,
                    recommendation: analysis.recommendation,
                    confidence: analysis.confidence,
                    riskLevel: analysis.riskLevel,
                    targetPrice: analysis.targetPrice,
                    stopLoss: analysis.stopLoss,
                    timeframe: analysis.timeframe,
                    keyLevels: analysis.keyLevels,
                    marketCondition: analysis.marketCondition,
                    volumeAnalysis: analysis.volumeAnalysis,
                    momentum: analysis.momentum,
                    volatility: analysis.volatility
                )
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func startAutoRefresh() {
        Timer.publish(every: 1800, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                Task { await self?.fetchCoins() }
            }
            .store(in: &cancellables)
    }
    
    private func calculateEnhancedFourteenDayStrategy(prices: [Double], volumes: [Double]) -> EnhancedFourteenDayAnalysis {
        guard prices.count >= 14 else {
            return EnhancedFourteenDayAnalysis.insufficientData()
        }
        
        let currentPrice = prices.last ?? 0
        
        // Technical Indicators
        let sma6 = calculateSMA(prices: prices, period: 6)
        let sma14 = calculateSMA(prices: prices, period: 14)
        let rsi = calculateRSI(prices: prices, period: 14)
        let (macd, signalLine) = calculateMACD(prices: prices)
        let (upperBollinger, lowerBollinger) = calculateBollingerBands(prices: prices, period: 14)
        let (stochasticK, stochasticD) = calculateStochastic(prices: prices, period: 14)
        let atr = calculateATR(prices: prices, period: 14)
        let vwap = calculateVWAP(prices: prices, volumes: volumes)
        let weeklySupport = calculateDynamicSupport(prices: prices)
        let weeklyResistance = calculateDynamicResistance(prices: prices)
        
        // Market Analysis
        let momentum = calculateMomentum(prices: prices)
        let volatility = calculateVolatility(prices: prices)
        let volumeAnalysis = analyzeVolume(volumes: volumes, prices: prices)
        let marketCondition = determineMarketCondition(prices: prices, rsi: rsi, volatility: volatility)
        
        // Key Levels
        let keyLevels = identifyKeyLevels(prices: prices, support: weeklySupport, resistance: weeklyResistance)
        
        // Generate comprehensive recommendation
        let recommendation = generateEnhancedRecommendation(
            currentPrice: currentPrice,
            sma3: sma6,
            sma7: sma14,
            rsi: rsi,
            macd: macd,
            signalLine: signalLine,
            upperBollinger: upperBollinger,
            lowerBollinger: lowerBollinger,
            stochasticK: stochasticK,
            stochasticD: stochasticD,
            support: weeklySupport,
            resistance: weeklyResistance,
            momentum: momentum,
            volatility: volatility,
            volumeAnalysis: volumeAnalysis,
            marketCondition: marketCondition
        )
        
        return EnhancedFourteenDayAnalysis(
            sma6: sma6,
            sma14: sma14,
            rsi: rsi,
            macd: macd,
            signalLine: signalLine,
            upperBollinger: upperBollinger,
            lowerBollinger: lowerBollinger,
            stochasticK: stochasticK,
            stochasticD: stochasticD,
            atr: atr,
            vwap: vwap,
            weeklySupport: weeklySupport,
            weeklyResistance: weeklyResistance,
            momentum: momentum,
            volatility: volatility,
            recommendation: recommendation.action,
            confidence: recommendation.confidence,
            riskLevel: recommendation.riskLevel,
            targetPrice: recommendation.targetPrice,
            stopLoss: recommendation.stopLoss,
            timeframe: "14-Day Short Term",
            keyLevels: keyLevels,
            marketCondition: marketCondition,
            volumeAnalysis: volumeAnalysis
        )
    }
    
    // MARK: - Technical Indicator Calculations
    
    private func calculateSMA(prices: [Double], period: Int) -> Double {
        guard prices.count >= period else { return prices.last ?? 0 }
        return prices.suffix(period).reduce(0, +) / Double(period)
    }
    
    private func calculateRSI(prices: [Double], period: Int) -> Double {
        guard prices.count > 1 else { return 50 }
        
        let changes = zip(prices, prices.dropFirst()).map { $1 - $0 }
        let recentChanges = Array(changes.suffix(min(period, changes.count)))
        
        let gains = recentChanges.filter { $0 > 0 }
        let losses = recentChanges.filter { $0 < 0 }.map(abs)
        
        let avgGain = gains.isEmpty ? 0 : gains.reduce(0, +) / Double(gains.count)
        let avgLoss = losses.isEmpty ? 0 : losses.reduce(0, +) / Double(losses.count)
        
        guard avgLoss > 0 else { return 100 }
        let rs = avgGain / avgLoss
        return 100 - (100 / (1 + rs))
    }
    
    private func calculateMACD(prices: [Double]) -> (macd: Double, signal: Double) {
        guard prices.count >= 12 else { return (0, 0) }
        
        let ema12 = calculateEMA(prices: prices, period: 12)
        let ema26 = calculateEMA(prices: prices, period: min(26, prices.count))
        let macd = ema12 - ema26
        
        let signal = macd * 0.9
        
        return (macd, signal)
    }
    
    private func calculateEMA(prices: [Double], period: Int) -> Double {
        guard !prices.isEmpty else { return 0 }
        guard prices.count >= period else { return prices.reduce(0, +) / Double(prices.count) }
        
        let multiplier = 2.0 / (Double(period) + 1.0)
        var ema = prices.first ?? 0
        
        for price in prices.dropFirst() {
            ema = (price * multiplier) + (ema * (1 - multiplier))
        }
        
        return ema
    }
    
    private func calculateBollingerBands(prices: [Double], period: Int) -> (upper: Double, lower: Double) {
        let sma = calculateSMA(prices: prices, period: period)
        let recentPrices = Array(prices.suffix(min(period, prices.count)))
        
        let variance = recentPrices.map { pow($0 - sma, 2) }.reduce(0, +) / Double(recentPrices.count)
        let standardDeviation = sqrt(variance)
        
        return (sma + (2 * standardDeviation), sma - (2 * standardDeviation))
    }
    
    private func calculateStochastic(prices: [Double], period: Int) -> (k: Double, d: Double) {
        guard prices.count >= period else { return (50, 50) }
        
        let recentPrices = Array(prices.suffix(period))
        let high = recentPrices.max() ?? 0
        let low = recentPrices.min() ?? 0
        let close = recentPrices.last ?? 0
        
        let k = low == high ? 50 : ((close - low) / (high - low)) * 100
        let d = k * 0.9 // Simplified D calculation
        
        return (k, d)
    }
    
    private func calculateATR(prices: [Double], period: Int) -> Double {
        guard prices.count > 1 else { return 0 }
        
        let trueRanges = zip(prices, prices.dropFirst()).map { abs($1 - $0) }
        let recentTR = Array(trueRanges.suffix(min(period, trueRanges.count)))
        
        return recentTR.isEmpty ? 0 : recentTR.reduce(0, +) / Double(recentTR.count)
    }
    
    private func calculateVWAP(prices: [Double], volumes: [Double]) -> Double {
        guard !prices.isEmpty, !volumes.isEmpty, prices.count == volumes.count else {
            return prices.last ?? 0
        }
        
        let priceVolume = zip(prices, volumes).map { $0 * $1 }.reduce(0, +)
        let totalVolume = volumes.reduce(0, +)
        
        return totalVolume > 0 ? priceVolume / totalVolume : prices.last ?? 0
    }
    
    private func calculateMomentum(prices: [Double]) -> Double {
        guard prices.count >= 2 else { return 0 }
        
        let currentPrice = prices.last ?? 0
        let startPrice = prices.first ?? 0
        
        guard startPrice > 0 else { return 0 }
        return ((currentPrice - startPrice) / startPrice) * 100
    }
    
    private func calculateVolatility(prices: [Double]) -> Double {
        guard prices.count > 1 else { return 0 }
        
        let returns = zip(prices, prices.dropFirst()).map { ($1 - $0) / $0 }
        let avgReturn = returns.reduce(0, +) / Double(returns.count)
        let variance = returns.map { pow($0 - avgReturn, 2) }.reduce(0, +) / Double(returns.count)
        
        return sqrt(variance) * 100
    }
    
    private func calculateDynamicSupport(prices: [Double]) -> Double {
        let low = prices.min() ?? 0
        let high = prices.max() ?? 0
        return low + (high - low) * 0.236 // Fibonacci support
    }
    
    private func calculateDynamicResistance(prices: [Double]) -> Double {
        let low = prices.min() ?? 0
        let high = prices.max() ?? 0
        return low + (high - low) * 0.764 // Fibonacci resistance
    }
    
    // MARK: - Analysis Functions
    
    private func analyzeVolume(volumes: [Double], prices: [Double]) -> VolumeAnalysis {
        guard !volumes.isEmpty, volumes.count == prices.count else {
            return VolumeAnalysis(trend: "Unknown", strength: "Low", divergence: false)
        }
        
        let avgVolume = volumes.reduce(0, +) / Double(volumes.count)
        let recentVolume = volumes.suffix(3).reduce(0, +) / 3.0
        let volumeRatio = recentVolume / avgVolume
        
        let priceChange = ((prices.last ?? 0) - (prices.first ?? 0)) / (prices.first ?? 1)
        let volumeChange = (recentVolume - avgVolume) / avgVolume
        
        let trend = volumeRatio > 1.2 ? "Increasing" : volumeRatio < 0.8 ? "Decreasing" : "Stable"
        let strength = volumeRatio > 1.5 ? "High" : volumeRatio > 1.0 ? "Medium" : "Low"
        let divergence = (priceChange > 0 && volumeChange < 0) || (priceChange < 0 && volumeChange > 0)
        
        return VolumeAnalysis(trend: trend, strength: strength, divergence: divergence)
    }
    
    private func determineMarketCondition(prices: [Double], rsi: Double, volatility: Double) -> String {
        let momentum = calculateMomentum(prices: prices)
        
        if volatility > 5 {
            return "High Volatility"
        } else if abs(momentum) < 2 && rsi > 40 && rsi < 60 {
            return "Sideways/Consolidating"
        } else if momentum > 5 && rsi < 70 {
            return "Bullish Trend"
        } else if momentum < -5 && rsi > 30 {
            return "Bearish Trend"
        } else if rsi > 75 {
            return "Overbought"
        } else if rsi < 25 {
            return "Oversold"
        } else {
            return "Neutral"
        }
    }
    
    private func identifyKeyLevels(prices: [Double], support: Double, resistance: Double) -> [KeyLevel] {
        var levels: [KeyLevel] = []
        
        levels.append(KeyLevel(price: support, type: "Support", strength: "Strong"))
        levels.append(KeyLevel(price: resistance, type: "Resistance", strength: "Strong"))
        
        // Add mid-level
        let midLevel = (support + resistance) / 2
        levels.append(KeyLevel(price: midLevel, type: "Pivot", strength: "Medium"))
        
        // Add recent highs and lows as potential levels
        if let recentHigh = prices.suffix(14).max(), recentHigh != resistance {
            levels.append(KeyLevel(price: recentHigh, type: "Recent High", strength: "Medium"))
        }
        
        if let recentLow = prices.suffix(14).min(), recentLow != support {
            levels.append(KeyLevel(price: recentLow, type: "Recent Low", strength: "Medium"))
        }
        
        return levels.sorted { $0.price < $1.price }
    }
    
    private func generateEnhancedRecommendation(
        currentPrice: Double,
        sma3: Double,
        sma7: Double,
        rsi: Double,
        macd: Double,
        signalLine: Double,
        upperBollinger: Double,
        lowerBollinger: Double,
        stochasticK: Double,
        stochasticD: Double,
        support: Double,
        resistance: Double,
        momentum: Double,
        volatility: Double,
        volumeAnalysis: VolumeAnalysis,
        marketCondition: String
    ) -> RecommendationResult {
        
        var bullishSignals = 0
        var bearishSignals = 0
        var signals: [String] = []
        var confidence = 0
        
        // Moving Average Analysis
        if sma3 > sma7 {
            bullishSignals += 2
            signals.append("Short-term MA above long-term MA")
            confidence += 15
        } else {
            bearishSignals += 2
            signals.append("Short-term MA below long-term MA")
            confidence += 15
        }
        
        // RSI Analysis
        if rsi < 30 {
            bullishSignals += 3
            signals.append("RSI indicates oversold conditions")
            confidence += 20
        } else if rsi > 70 {
            bearishSignals += 3
            signals.append("RSI indicates overbought conditions")
            confidence += 20
        } else if rsi > 45 && rsi < 55 {
            signals.append("RSI in neutral zone")
            confidence += 5
        }
        
        // MACD Analysis
        if macd > signalLine && macd > 0 {
            bullishSignals += 2
            signals.append("MACD shows bullish momentum")
            confidence += 15
        } else if macd < signalLine && macd < 0 {
            bearishSignals += 2
            signals.append("MACD shows bearish momentum")
            confidence += 15
        }
        
        // Bollinger Bands Analysis
        if currentPrice < lowerBollinger {
            bullishSignals += 2
            signals.append("Price below lower Bollinger Band (potential reversal)")
            confidence += 15
        } else if currentPrice > upperBollinger {
            bearishSignals += 2
            signals.append("Price above upper Bollinger Band (potential reversal)")
            confidence += 15
        }
        
        // Stochastic Analysis
        if stochasticK < 20 && stochasticD < 20 {
            bullishSignals += 1
            signals.append("Stochastic indicates oversold")
            confidence += 10
        } else if stochasticK > 80 && stochasticD > 80 {
            bearishSignals += 1
            signals.append("Stochastic indicates overbought")
            confidence += 10
        }
        
        // Support/Resistance Analysis
        let distanceToSupport = abs(currentPrice - support) / currentPrice
        let distanceToResistance = abs(currentPrice - resistance) / currentPrice
        
        if currentPrice > resistance {
            bullishSignals += 2
            signals.append("Price broke above resistance")
            confidence += 20
        } else if currentPrice < support {
            bearishSignals += 2
            signals.append("Price broke below support")
            confidence += 20
        } else if distanceToSupport < 0.02 {
            bullishSignals += 1
            signals.append("Price near support level")
            confidence += 10
        } else if distanceToResistance < 0.02 {
            bearishSignals += 1
            signals.append("Price near resistance level")
            confidence += 10
        }
        
        // Momentum Analysis
        if momentum > 10 {
            bullishSignals += 2
            signals.append("Strong positive momentum")
            confidence += 15
        } else if momentum < -10 {
            bearishSignals += 2
            signals.append("Strong negative momentum")
            confidence += 15
        }
        
        // Volume Analysis
        if volumeAnalysis.strength == "High" {
            confidence += 10
            if volumeAnalysis.trend == "Increasing" {
                signals.append("High volume supports current move")
            }
        }
        
        if volumeAnalysis.divergence {
            signals.append("Volume divergence detected - trend may weaken")
            confidence += 5
        }
        
        // Determine final recommendation
        let totalSignals = bullishSignals + bearishSignals
        let netBullish = bullishSignals - bearishSignals
        
        var action: String
        var riskLevel: String
        var targetPrice: Double?
        var stopLoss: Double?
        
        confidence = min(confidence, 95) // Cap confidence at 95%
        
        if abs(netBullish) < 2 || totalSignals < 3 {
            action = "HOLD"
            riskLevel = "Medium"
        } else if netBullish >= 3 {
            action = "BUY"
            riskLevel = volatility > 5 ? "High" : "Medium"
            targetPrice = resistance * 1.05
            stopLoss = support * 0.98
        } else if netBullish <= -3 {
            action = "SELL"
            riskLevel = volatility > 5 ? "High" : "Medium"
            targetPrice = support * 0.95
            stopLoss = resistance * 1.02
        } else {
            action = "HOLD"
            riskLevel = "Medium"
        }
        
        // Adjust for market condition
        if marketCondition == "High Volatility" {
            riskLevel = "High"
            confidence = max(confidence - 20, 30)
        }
        
        let finalRecommendation = "\(action) - \(signals.joined(separator: " | "))"
        
        return RecommendationResult(
            action: finalRecommendation,
            confidence: confidence,
            riskLevel: riskLevel,
            targetPrice: targetPrice,
            stopLoss: stopLoss
        )
    }
}


