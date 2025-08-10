//
//  StockMappingTests.swift
//  stocksapp
//
//  Created by Gihan Abeyratne
//

import XCTest
@testable import stocksapp

final class StockMappingTests: XCTestCase {
    func testMarketResult_toStock_success() {
        let mr = MarketResult(
            symbol: "AAPL",
            shortName: "Apple",
            fullExchangeName: nil, exchange: nil, exchangeTimezoneName: nil,
            exchangeTimezoneShortName: nil, region: nil, quoteType: nil, market: nil,
            marketState: nil, language: nil, gmtOffSetMilliseconds: nil,
            exchangeDataDelayedBy: nil, firstTradeDateMilliseconds: nil, priceHint: nil,
            sourceInterval: nil, tradeable: nil, cryptoTradeable: nil,
            hasPrePostMarketData: nil, triggerable: nil, customPriceAlertConfidence: nil,
            regularMarketTime: nil,
            regularMarketPrice: PriceData(raw: 120, fmt: nil),
            regularMarketPreviousClose: PriceData(raw: 100, fmt: nil),
            spark: nil
        )
        
        let stock = mr.toStock()
        XCTAssertEqual(stock?.symbol, "AAPL")
        XCTAssertEqual(stock?.price, 120)
        XCTAssertEqual(stock?.change, 20)
        XCTAssertEqual(round((stock?.changePercent ?? 0)*100)/100, 20.0)
    }
    
    func testStockDetail_toStock_success() {
        let sd = StockDetail(
            price: StockPrice(
                regularMarketPrice: PriceData(raw: 200, fmt: nil),
                regularMarketChange: PriceData(raw: 2, fmt: nil),
                regularMarketChangePercent: PriceData(raw: 0.01, fmt: nil),
                regularMarketTime: nil, regularMarketPreviousClose: nil,
                regularMarketOpen: nil, regularMarketDayHigh: nil, regularMarketDayLow: nil,
                regularMarketVolume: VolumeData(raw: 1234, fmt: nil, longFmt: nil),
                marketCap: PriceData(raw: 1_000_000_000, fmt: nil),
                symbol: "TSLA", shortName: "Tesla", longName: "Tesla Inc."
            ),
            summaryDetail: nil,
            quoteType: nil
        )
        
        let stock = sd.toStock()
        XCTAssertEqual(stock?.symbol, "TSLA")
        XCTAssertEqual(stock?.volume, 1234)
        XCTAssertEqual(stock?.marketCap, 1_000_000_000)
        XCTAssertEqual(stock?.changePercent, 1.0) 
    }
}
