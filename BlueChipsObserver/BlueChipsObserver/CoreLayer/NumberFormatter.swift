//
//  NumberFormatter.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

final class NumberFormatterHelper {
    
    static let shared = NumberFormatterHelper()
    
    private let currencyFormatter: NumberFormatter
    
    private init() {
        currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.currencyCode = "USD"
        currencyFormatter.maximumFractionDigits = 1
    }
    
    func formatLargeNumber(_ number: Double) -> String {
        return currencyFormatter.string(from: NSNumber(value: number)) ?? "$\(number)"
    }
}
