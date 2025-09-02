//
//  TokenLogo.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 29/08/25.
//

import SwiftUI

struct TokenLogo: View {
    let name: String
    
    private var logoURL: URL? {
        switch name.lowercased() {
        case "bitcoin":
            return URL(string: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png")
        case "ethereum":
            return URL(string: "https://assets.coingecko.com/coins/images/279/large/ethereum.png")
        default:
            return nil
        }
    }
    
    var body: some View {
        if let url = logoURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .clipShape(Circle())
                        .overlay(
                            Circle().stroke(Color.cyan, lineWidth: 2)
                        )
                case .failure(_):
                    fallbackView
                @unknown default:
                    fallbackView
                }
            }
        } else {
            fallbackView
        }
    }
    
    private var fallbackView: some View {
        Circle()
            .fill(Color.gray)
            .overlay(
                Text("?")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            )
    }
}
