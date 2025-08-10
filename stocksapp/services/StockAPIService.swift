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
