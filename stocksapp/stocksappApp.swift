//
//  stocksappApp.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import SwiftUI

@main
struct stocksappApp: App {
    
    init() {
        _ = DIContainer.shared
    }
    
    var body: some Scene {
        WindowGroup {
            StockListView()
        }
    }
}
