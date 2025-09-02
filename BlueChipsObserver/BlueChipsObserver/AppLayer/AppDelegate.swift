//
//  AppDelegate.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import SwiftUI
import BackgroundTasks
import Foundation

class AppDelegate: NSObject, UIApplicationDelegate {
    private let taskIdentifier = Constants.backgroundTaskIdentifier
    private let defaults = UserDefaults.standard
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        registerBackgroundTask()
        NotificationService.requestAuthorization()
        scheduleNextBackgroundTask()
        return true
    }
    
    private func registerBackgroundTask() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: taskIdentifier, using: .main) { [weak self] task in
            self?.handleBackgroundProcessingTask(task: task as! BGProcessingTask)
        }
    }
    
    private func handleBackgroundProcessingTask(task: BGProcessingTask) {
        scheduleNextBackgroundTask()
        
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
            print("Background task expired")
        }
        
        Task {
            do {
                let analyses = try await analyzeTokens()
                try await processAnalyses(analyses)
                try saveAnalyses(analyses)
                task.setTaskCompleted(success: true)
                print("Background task completed successfully")
            } catch {
                print("Background task error: \(error)")
                task.setTaskCompleted(success: false)
            }
        }
    }
    
    private func analyzeTokens() async throws -> [String: AnalysisResult] {
        let viewModel = CryptoViewModel()
        await viewModel.fetchCoins()
        
        var analyses: [String: AnalysisResult] = [:]
        for tokenID in viewModel.coins.keys.sorted() {
            await viewModel.analyzeToken(tokenID)
            if let result = viewModel.analysisResult {
                analyses[tokenID] = result
            }
        }
        return analyses
    }
    
    private func processAnalyses(_ currentAnalyses: [String: AnalysisResult]) async throws {
        let previousAnalyses = try loadPreviousAnalyses()
        
        for (tokenID, analysis) in currentAnalyses {
            if let previous = previousAnalyses[tokenID] {
                let priceChangePercent = ((analysis.price - previous.price) / previous.price) * 100
                let recommendationChanged = previous.recommendation != analysis.recommendation
                
                if abs(priceChangePercent) > 5 || recommendationChanged {
                    try await NotificationService.scheduleNotification(
                        for: tokenID,
                        analysis: analysis,
                        priceChangePercent: priceChangePercent
                    )
                }
            }
        }
    }
    
    private func loadPreviousAnalyses() throws -> [String: StoredAnalysis] {
        guard let data = defaults.data(forKey: Constants.previousAnalysesKey) else {
            return [:]
        }
        return try JSONDecoder().decode([String: StoredAnalysis].self, from: data)
    }
    
    private func saveAnalyses(_ analyses: [String: AnalysisResult]) throws {
        let storedAnalyses: [String: StoredAnalysis] = analyses.reduce(into: [:]) { result, element in
            result[element.key] = StoredAnalysis(price: element.value.price, recommendation: element.value.recommendation)
        }
        let data = try JSONEncoder().encode(storedAnalyses)
        defaults.set(data, forKey: Constants.previousAnalysesKey)
    }
    
    private func scheduleNextBackgroundTask() {
        let request = BGProcessingTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 3600)
        request.requiresNetworkConnectivity = true
        request.requiresExternalPower = false
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("Scheduled background task: \(taskIdentifier) at \(Date())")
        } catch {
            print("Failed to schedule background task: \(error)")
        }
    }
}
