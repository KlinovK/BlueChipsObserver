//
//  NotificationService.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation
import UserNotifications

class NotificationService {
    static func scheduleNotification(for tokenID: String, analysis: AnalysisResult, priceChangePercent: Double) async throws {
        let content = UNMutableNotificationContent()
        content.title = "Crypto Alert: \(analysis.tokenName) (\(analysis.tokenSymbol))"
        content.body = """
        Price: \(String(format: "%.2f", analysis.price)) (\(String(format: "%.2f%%", priceChangePercent)))
        Recommendation: \(analysis.recommendation)
        Confidence: \(analysis.confidence)%
        """
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
}
