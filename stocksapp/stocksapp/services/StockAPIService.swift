//
//  StockAPIService.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation

// MARK: - Stock API Service Protocol
protocol StockAPIServiceProtocol {
    func fetchMarketSummary() async throws -> [Stock]
    func fetchStockDetail(symbol: String) async throws -> Stock
}

// MARK: - Stock API Service Implementation
class StockAPIService: StockAPIServiceProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    // MARK: - Public Methods
    
    /// Fetch market summary with list of stocks
    func fetchMarketSummary() async throws -> [Stock] {
        let response = try await networkService.request(
            endpoint: APIEndpoints.Market.summary,
            responseType: MarketSummaryResponse.self,
            parameters: nil
        )
        
        let results = response.marketSummaryAndSparkResponse.result
        if results.isEmpty {
            throw APIError.noData
        }
        
        // Convert API models to UI models
        let stocks = results.compactMap { $0.toStock() }
        
        if stocks.isEmpty {
            throw APIError.noData
        }
        
        return stocks
    }
    
    /// Fetch detailed information for a specific stock
    func fetchStockDetail(symbol: String) async throws -> Stock {
        let endpoint = APIEndpoints.Stock.summary(symbol: symbol)
        
        let response = try await networkService.request(
            endpoint: endpoint,
            responseType: StockSummaryResponse.self,
            parameters: nil
        )
        
        guard let result = response.quoteSummary.result?.first else {
            throw APIError.noData
        }
        
        guard let stock = result.toStock() else {
            throw APIError.decodingError(NSError(domain: "StockConversion", code: 0))
        }
        
        return stock
    }
}

// MARK: - Mock Implementation for Testing
//class MockStockAPIService: StockAPIServiceProtocol {
//    private var shouldThrowError = false
//    private var mockStocks: [Stock] = []
//    private var mockDetailStock: Stock?
//    
//    init() {
//        setupMockData()
//    }
//    
//    func setShouldThrowError(_ shouldThrow: Bool) {
//        self.shouldThrowError = shouldThrow
//    }
//    
//    func fetchMarketSummary() async throws -> [Stock] {
//        if shouldThrowError {
//            throw APIError.networkError(NSError(domain: "Mock", code: 0))
//        }
//        
//        // Simulate network delay
//        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
//        
//        return mockStocks
//    }
//    
//    func fetchStockDetail(symbol: String) async throws -> Stock {
//        if shouldThrowError {
//            throw APIError.networkError(NSError(domain: "Mock", code: 0))
//        }
//        
//        // Simulate network delay
//        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
//        
//        if let mockStock = mockDetailStock, mockStock.symbol == symbol {
//            return mockStock
//        }
//        
//        // Return the first matching stock from mock data or create a detailed version
//        if let stock = mockStocks.first(where: { $0.symbol == symbol }) {
//            return Stock(
//                symbol: stock.symbol,
//                shortName: stock.shortName,
//                longName: stock.longName ?? "\(stock.shortName) Inc.",
//                price: stock.price,
//                change: stock.change,
//                changePercent: stock.changePercent,
//                volume: stock.volume ?? Int.random(in: 1_000_000...50_000_000),
//                marketCap: Double.random(in: 1_000_000_000...500_000_000_000)
//            )
//        }
//        
//        throw APIError.noData
//    }
//    
//    private func setupMockData() {
//        mockStocks = [
//            Stock(symbol: "AAPL", shortName: "Apple Inc.", longName: "Apple Inc.",
//                  price: 175.43, change: 2.15, changePercent: 1.24,
//                  volume: 45_678_900, marketCap: 2_750_000_000_000),
//            Stock(symbol: "GOOGL", shortName: "Alphabet Inc.", longName: "Alphabet Inc. Class A",
//                  price: 134.56, change: -1.23, changePercent: -0.91,
//                  volume: 23_456_789, marketCap: 1_680_000_000_000),
//            Stock(symbol: "MSFT", shortName: "Microsoft Corp.", longName: "Microsoft Corporation",
//                  price: 378.85, change: 4.32, changePercent: 1.15,
//                  volume: 34_567_890, marketCap: 2_810_000_000_000),
//            Stock(symbol: "TSLA", shortName: "Tesla Inc.", longName: "Tesla, Inc.",
//                  price: 208.91, change: -5.67, changePercent: -2.64,
//                  volume: 78_901_234, marketCap: 665_000_000_000),
//            Stock(symbol: "AMZN", shortName: "Amazon.com Inc.", longName: "Amazon.com, Inc.",
//                  price: 145.32, change: 1.89, changePercent: 1.32,
//                  volume: 56_789_012, marketCap: 1_510_000_000_000)
//        ]
//        
//        mockDetailStock = mockStocks.first
//    }
//}
