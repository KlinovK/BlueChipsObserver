//
//  BlueChipsObserverApp.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 04/08/25.
//

import SwiftUI
import UIKit

@main
struct BlueChipsObserverApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            CryptoView()
        }
    }
}
