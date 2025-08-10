//
//  StockAPIServiceTests.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import XCTest
@testable import stocksapp

final class StockAPIServiceTests: XCTestCase {
    private func makeSession(data: Data, status: Int = 200) -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [URLProtocolMock.self]
        URLProtocolMock.handler = { request in
            let url = request.url!
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
        return URLSession(configuration: config)
    }

    func testFetchMarketSummary_decodesStocks() async throws {
    
        let json = """
        {
          "marketSummaryAndSparkResponse": {
            "result": [{
              "symbol": "AAPL",
              "shortName": "Apple",
              "regularMarketPrice": {"raw": 120.0},
              "regularMarketPreviousClose": {"raw": 100.0}
            }]
          }
        }
        """.data(using: .utf8)!

        let network = NetworkService(session: makeSession(data: json))
        let svc = StockAPIService(networkService: network)

        let stocks = try await svc.fetchMarketSummary()
        XCTAssertEqual(stocks.count, 1)
        XCTAssertEqual(stocks[0].symbol, "AAPL")
    }

    func testFetchStockDetail_handlesNoData() async {
        let json = """
        {"quoteSummary":{"result":null,"error":null}}
        """.data(using: .utf8)!

        let network = NetworkService(session: makeSession(data: json))
        let svc = StockAPIService(networkService: network)

        do {
            _ = try await svc.fetchStockDetail(symbol: "AAPL")
            XCTFail("Expected error")
        } catch let e as APIError {
            if case .noData = e {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected .noData, got \(e)")
            }
        } catch {
            XCTFail("Unexpected error \(error)")
        }
    }
}
