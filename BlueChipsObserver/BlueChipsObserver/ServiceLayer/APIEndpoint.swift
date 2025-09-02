//
//  APIEndpoint.swift
//  BlueChipsObserver
//
//  Created by Константин Клинов on 01/09/25.
//

import Foundation

protocol APIEndpoint {
    var path: String { get }
    var params: [String: String] { get }
}
