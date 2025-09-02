//
//  CryptoView.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import SwiftUI

struct CryptoView: View {
    @StateObject private var viewModel = CryptoViewModel()
    @State private var selectedCrypto: String? = nil
    @State private var showExpandedView = false
    
    var body: some View {
        ZStack {
            if showExpandedView {
                expandedAnalysisView
            } else {
                mainButtonsView
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showExpandedView)
        .onAppear {
            Task { await viewModel.fetchCoins() }
        }
    }
}

// MARK: - Main Home Screen

extension CryptoView {
    private var mainButtonsView: some View {
        ZStack {
            backgroundGradient.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                if viewModel.isLoading {
                    loadingView
                } else {
                    VStack(spacing: 20) {
                        cryptoButton(coinId: "bitcoin")
                        cryptoButton(coinId: "ethereum")
                    }
                }
                
                if let error = viewModel.error {
                    errorView(error)
                }
                
                Spacer()
            }
            .padding()
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 10) {
            ProgressView()
                .scaleEffect(1.5)
                .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
            Text("Loading market data...")
                .font(.custom("PressStart2P", size: 10))
                .foregroundColor(.cyan)
        }
        .padding()
    }
    
    private func errorView(_ error: String) -> some View {
        Text("Error: \(error)")
            .font(.custom("PressStart2P", size: 8))
            .foregroundColor(.red)
            .padding()
            .multilineTextAlignment(.center)
    }
}

// MARK: - Expanded Analysis Screen

extension CryptoView {
    private var expandedAnalysisView: some View {
        ZStack {
            backgroundGradient.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    analysisHeader
                    
                    if let crypto = selectedCrypto {
                        analysisContent(for: crypto)
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding(.top)
            }
        }
    }
    
    private var analysisHeader: some View {
        HStack {
            Button("← BACK") {
                showExpandedView = false
                selectedCrypto = nil
            }
            .buttonStyle(CryptoPunkButtonStyle())
            
            Spacer()
            
            Text("\(selectedCrypto?.uppercased() ?? "") Analysis")
                .font(.custom("PressStart2P", size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            Button("↻") {
                if let crypto = selectedCrypto {
                    Task { await viewModel.analyzeToken(crypto) }
                }
            }
            .buttonStyle(CryptoPunkButtonStyle())
        }
        .padding(.horizontal)
    }
    
    private func analysisContent(for crypto: String) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            priceInfoView(crypto: crypto)
            
            if let analysis = viewModel.analysisResult, analysis.token == crypto {
                technicalIndicatorsView(analysis: analysis)
                recommendationView(analysis: analysis)
            } else {
                analysisLoadingView
            }
        }
        .padding(.horizontal)
    }
    
    private var analysisLoadingView: some View {
        VStack {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
            Text("Analyzing market data...")
                .font(.custom("PressStart2P", size: 10))
                .foregroundColor(.cyan)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.9))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.cyan, lineWidth: 3)
                )
        )
    }
}

// MARK: - Components

extension CryptoView {
    private func cryptoButton(coinId: String) -> some View {
        Button(action: {
            selectedCrypto = coinId
            Task { await viewModel.analyzeToken(coinId) }
            showExpandedView = true
        }) {
            TokenLogo(name: coinId)
                .frame(width: 160, height: 160)
                .padding()
                .background(
                    Circle()
                        .fill(Color.black.opacity(0.85))
                        .overlay(Circle().stroke(Color.cyan, lineWidth: 3))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func priceInfoView(crypto: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TokenLogo(name: crypto).frame(width: 24, height: 24)
                Text("Current Price")
                    .font(.custom("PressStart2P", size: 14))
                    .foregroundColor(.white)
            }
            
            if let coinData = viewModel.coins[crypto] {
                Text("Price: $\(String(format: "%.2f", coinData.currentPrice))")
                    .font(.custom("PressStart2P", size: 12))
                    .foregroundColor(.cyan)
                
                Text("24h Volume: $\(NumberFormatterHelper.shared.formatLargeNumber(coinData.totalVolume))")
                    .font(.custom("PressStart2P", size: 12))
                    .foregroundColor(.cyan)
                
                let changeColor: Color = coinData.priceChangePercentage24h >= 0 ? .green : .red
                Text("24h Change: \(String(format: "%.2f%%", coinData.priceChangePercentage24h))")
                    .font(.custom("PressStart2P", size: 12))
                    .foregroundColor(changeColor)
                
                Text("Market Cap: $\(NumberFormatterHelper.shared.formatLargeNumber(coinData.marketCap))")
                    .font(.custom("PressStart2P", size: 12))
                    .foregroundColor(.cyan)
            } else {
                Text("Loading price data...")
                    .font(.custom("PressStart2P", size: 12))
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.7))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.green, lineWidth: 2))
        )
    }
    
    private func technicalIndicatorsView(analysis: AnalysisResult) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Technical Indicators")
                .font(.custom("PressStart2P", size: 14))
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 8) {
                if let rsi = analysis.rsi {
                    let rsiStatus = rsi > 70 ? "Overbought" : rsi < 30 ? "Oversold" : "Neutral"
                    let rsiColor: Color = rsi > 70 ? .red : rsi < 30 ? .green : .yellow
                    indicatorRow(name: "RSI", value: String(format: "%.1f", rsi), color: rsiColor, status: rsiStatus)
                }
                if let smaShort = analysis.smaShort {
                    let comparison = analysis.price > smaShort ? "Above" : "Below"
                    indicatorRow(name: "SMA 20", value: "$\(String(format: "%.2f", smaShort))", color: .blue, status: comparison)
                }
                if let smaLong = analysis.smaLong {
                    let comparison = analysis.price > smaLong ? "Above" : "Below"
                    indicatorRow(name: "SMA 50", value: "$\(String(format: "%.2f", smaLong))", color: .cyan, status: comparison)
                }
                if let volume = viewModel.coins[analysis.token]?.totalVolume {
                    let volumeStatus = volume > 1_000_000_000 ? "High" : volume > 500_000_000 ? "Medium" : "Low"
                    indicatorRow(name: "Volume", value: NumberFormatterHelper.shared.formatLargeNumber(volume), color: .purple, status: volumeStatus)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.7))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.yellow, lineWidth: 2))
        )
    }
    
    private func indicatorRow(name: String, value: String, color: Color, status: String) -> some View {
        HStack {
            Text("\(name):")
                .font(.custom("PressStart2P", size: 11))
                .foregroundColor(color)
            
            Spacer()
            
            Text(value)
                .font(.custom("PressStart2P", size: 11))
                .foregroundColor(color)
            
            Text("(\(status))")
                .font(.custom("PressStart2P", size: 9))
                .foregroundColor(.gray)
        }
    }
    
    private func recommendationView(analysis: AnalysisResult) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Trading Signal")
                .font(.custom("PressStart2P", size: 14))
                .foregroundColor(.white)
            
            let recommendation = analysis.recommendation
            let recommendationColor: Color = {
                if recommendation.lowercased().contains("buy") { return .green }
                else if recommendation.lowercased().contains("sell") { return .red }
                else { return .yellow }
            }()
            
            Text(recommendation.uppercased())
                .font(.custom("PressStart2P", size: 12))
                .foregroundColor(recommendationColor)
                .padding(.vertical, 4)
                .multilineTextAlignment(.leading)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.7))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white, lineWidth: 2))
        )
    }
}

// MARK: - Helpers

extension CryptoView {
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.8)]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Custom Button Style

struct CryptoPunkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("PressStart2P", size: 12))
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(configuration.isPressed ? Color.cyan : Color.black)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.green, lineWidth: 2))
            )
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}
