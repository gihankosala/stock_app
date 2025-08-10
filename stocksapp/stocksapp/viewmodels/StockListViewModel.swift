//
//  StockListViewModel.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation
import SwiftUI

@MainActor
class StockListViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var stocks: [Stock] = []
    @Published var filteredStocks: [Stock] = []
    @Published var searchText: String = "" {
        didSet {
            filterStocks()
        }
    }
    @Published var isLoading: Bool = false
    @Published var isRefreshing: Bool = false
    @Published var errorMessage: String?
    @Published var lastUpdateTime: Date?
    
    // MARK: - Private Properties
    private let apiService: StockAPIServiceProtocol
    private var refreshTask: Task<Void, Never>?
    private let refreshInterval: TimeInterval = 8.0 // 8 seconds
    
    // MARK: - Initialization
    init(apiService: StockAPIServiceProtocol = DIContainer.shared.stockAPIService) {
        self.apiService = apiService
    }
    
    // MARK: - Public Methods
    
    /// Initial load of stocks and start auto-refresh
    func loadStocks() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            await fetchStocks()
            startAutoRefresh()
        }
    }
    
    /// Manual refresh triggered by user
    func refreshStocks() {
        guard !isRefreshing else { return }
        
        isRefreshing = true
        Task {
            await fetchStocks()
            isRefreshing = false
        }
    }
    
    /// Stop auto-refresh (called when view disappears)
    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }
    
    /// Start auto-refresh timer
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
                await fetchStocks(isBackgroundRefresh: true)
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// Fetch stocks from API
    private func fetchStocks(isBackgroundRefresh: Bool = false) async {
        do {
            let newStocks = try await apiService.fetchMarketSummary()
            
            // Update UI on main thread
            await MainActor.run {
                self.stocks = newStocks
                self.filterStocks()
                self.lastUpdateTime = Date()
                self.errorMessage = nil
                self.isLoading = false
                
                if !isBackgroundRefresh {
                    self.isRefreshing = false
                }
            }
            
        } catch {
            // Handle error on main thread
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                self.isRefreshing = false
            }
        }
    }
    
    /// Filter stocks based on search text
    private func filterStocks() {
        if searchText.isEmpty {
            filteredStocks = stocks
        } else {
            filteredStocks = stocks.filter { stock in
                stock.symbol.localizedCaseInsensitiveContains(searchText) ||
                stock.shortName.localizedCaseInsensitiveContains(searchText)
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
    
    var hasStocks: Bool {
        return !stocks.isEmpty
    }
    
    var isSearching: Bool {
        return !searchText.isEmpty
    }
    
    var searchResultsCount: Int {
        return filteredStocks.count
    }
}

// MARK: - Lifecycle Management
extension StockListViewModel {
    func onAppear() {
        if stocks.isEmpty {
            loadStocks()
        } else {
            startAutoRefresh()
        }
    }
    
    func onDisappear() {
        stopAutoRefresh()
    }
}

// MARK: - Error Handling Helpers
extension StockListViewModel {
    func clearError() {
        errorMessage = nil
    }
    
    func retryLoading() {
        clearError()
        loadStocks()
    }
}
