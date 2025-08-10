//
//  StockDetailViewModel.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation
import SwiftUI

@MainActor
class StockDetailViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var stock: Stock?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var lastUpdateTime: Date?
    
    // MARK: - Private Properties
    private let apiService: StockAPIServiceProtocol
    private let initialStock: Stock
    private var refreshTask: Task<Void, Never>?
    private let refreshInterval: TimeInterval = 8.0 // 8 seconds (same as list)
    
    // MARK: - Initialization
    init(
        stock: Stock,
        apiService: StockAPIServiceProtocol = DIContainer.shared.stockAPIService
    ) {
        self.initialStock = stock
        self.stock = stock // Show initial data immediately
        self.apiService = apiService
    }
    
    // MARK: - Public Methods
    
    /// Load detailed stock data
    func loadDetailedStock() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            await fetchStockDetail()
            startAutoRefresh()
        }
    }
    
    /// Manual refresh
    func refreshStock() {
        Task {
            await fetchStockDetail()
        }
    }
    
    /// Start auto-refresh for detail view
    func startAutoRefresh() {
        // Cancel existing task first
        stopAutoRefresh()
        
        refreshTask = Task {
            while !Task.isCancelled {
                // Wait for the interval
                try? await Task.sleep(nanoseconds: UInt64(refreshInterval * 1_000_000_000))
                
                // Check if task is still valid
                guard !Task.isCancelled else { break }
                
                // Fetch new data (background refresh)
                await fetchStockDetail(isBackgroundRefresh: true)
            }
        }
    }
    
    /// Stop auto-refresh
    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }
    
    // MARK: - Private Methods
    
    private func fetchStockDetail(isBackgroundRefresh: Bool = false) async {
        do {
            let detailedStock = try await apiService.fetchStockDetail(symbol: initialStock.symbol)
            
            await MainActor.run {
                self.stock = detailedStock
                self.lastUpdateTime = Date()
                self.errorMessage = nil
                self.isLoading = false
            }
            
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                
                // If this is the first load and it fails, keep the initial stock data
                if self.stock == nil {
                    self.stock = self.initialStock
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    var formattedLastUpdateTime: String {
        guard let lastUpdateTime = lastUpdateTime else {
            return "Never"
        }
        
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        return formatter.string(from: lastUpdateTime)
    }
    
    var stockSymbol: String {
        return stock?.symbol ?? initialStock.symbol
    }
    
    var stockName: String {
        return stock?.longName ?? stock?.shortName ?? initialStock.shortName
    }
}

// MARK: - Lifecycle Management
extension StockDetailViewModel {
    func onAppear() {
        loadDetailedStock()
    }
    
    func onDisappear() {
        stopAutoRefresh()
    }
}

// MARK: - Error Handling
extension StockDetailViewModel {
    func clearError() {
        errorMessage = nil
    }
    
    func retryLoading() {
        clearError()
        loadDetailedStock()
    }
}
