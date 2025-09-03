# BlueChipsObserver

A lightweight project built with SwiftUI, providing real-time market analysis for Bitcoin (BTC) and Ethereum (ETH) on iOS devices.

Key Features:

Real-Time Analysis: Monitor BTC and ETH prices with live market data.
Technical Indicators: Analyze Relative Strength Index (RSI), 20-day Simple Moving Average (SMA 20), and 50-day Simple Moving Average (SMA 50).
Volume Tracking: View trading volume to support informed trading decisions.
Trading Signals: Receive actionable trading signals based on a 50-day price range.
Push Notifications: Get alerts for significant price changes or market events, powered by the Background Tasks framework for efficient background processing.

BlueChipsObserver utilizes the Background Tasks framework to schedule and manage background activities, such as refreshing market data or delivering timely notifications, ensuring a responsive and efficient user experience. With its sleek SwiftUI interface and robust analytics, BlueChipsObserver empowers users to stay ahead in the crypto market.

## Architecture

CryptoTracker follows the **MVVM** (Model-View-ViewModel) pattern and is organized into clean, modular layers:

### Layered Structure:

- ** Presentation Layer**  
  Handles UI rendering, user interactions, and business logic.

- ** Model Layer**  
  Contains data models, parsing logic (Decodable), and domain representations.

- ** Service Layer**  
  Responsible for:
  - Networking (API abstraction over `URLSession`)
  - Local notifications

- ** Application Layer**  
  Handles:
  - App entry point (`AppDelegate`, `SceneDelegate`)

- ** Core Layer**  
  Shared logic and utilities:
  - Helper managers
  - Formatters

## Getting Started

### Prerequisites

- Xcode 16+
- iOS 16.0+
- Swift 5.9+

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/BlueChipsObserver.git
   cd CryptoTracker
