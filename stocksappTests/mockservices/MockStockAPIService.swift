//
//  MockStockAPIService.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation
@testable import stocksapp

final class MockStockAPIService: StockAPIServiceProtocol {
    var marketSummaryResult: Result<[Stock], Error> = .success([])
    var detailResultBySymbol: [String: Result<Stock, Error>] = [:]
    
    func fetchMarketSummary() async throws -> [Stock] {
        switch marketSummaryResult {
        case .success(let stocks): return stocks
        case .failure(let err): throw err
        }
    }
    
    func fetchStockDetail(symbol: String) async throws -> Stock {
        if let r = detailResultBySymbol[symbol] {
            switch r {
            case .success(let s): return s
            case .failure(let e): throw e
            }
        }
        throw APIError.noData
    }
}
