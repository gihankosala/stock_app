//
//  Stock.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation

// MARK: - Stock List Response
struct MarketSummaryResponse: Codable {
    let marketSummaryAndSparkResponse: MarketSummaryData
}

struct MarketSummaryData: Codable {
    let result: [MarketResult]
}

struct MarketResult: Codable {
    let symbol: String?
    let shortName: String?
    let fullExchangeName: String?
    let exchange: String?
    let exchangeTimezoneName: String?
    let exchangeTimezoneShortName: String?
    let region: String?
    let quoteType: String?
    let market: String?
    let marketState: String?
    let language: String?
    let gmtOffSetMilliseconds: Int?
    let exchangeDataDelayedBy: Int?
    let firstTradeDateMilliseconds: Int?
    let priceHint: Int?
    let sourceInterval: Int?
    let tradeable: Bool?
    let cryptoTradeable: Bool?
    let hasPrePostMarketData: Bool?
    let triggerable: Bool?
    let customPriceAlertConfidence: String?
    let regularMarketTime: MarketTime?
    let regularMarketPrice: PriceData?
    let regularMarketPreviousClose: PriceData?
    let spark: SparkData?
}

struct SparkData: Codable {
    let symbol: String?
    let start: Int?
    let end: Int?
    let dataGranularity: Int?
    let previousClose: Double?
    let chartPreviousClose: Double?
    let timestamp: [Int]?
    let close: [Double]?
}

// MARK: - Stock Detail Response
struct StockSummaryResponse: Codable {
    let quoteSummary: QuoteSummary
}

struct QuoteSummary: Codable {
    let result: [StockDetail]?
    let error: String?
}

struct StockDetail: Codable {
    let price: StockPrice?
    let summaryDetail: SummaryDetail?
    let quoteType: QuoteType?
}

struct StockPrice: Codable {
    let regularMarketPrice: PriceData?
    let regularMarketChange: PriceData?
    let regularMarketChangePercent: PriceData?
    let regularMarketTime: MarketTime?
    let regularMarketPreviousClose: PriceData?
    let regularMarketOpen: PriceData?
    let regularMarketDayHigh: PriceData?
    let regularMarketDayLow: PriceData?
    let regularMarketVolume: VolumeData?
    let marketCap: PriceData?
    let symbol: String?
    let shortName: String?
    let longName: String?
}

struct SummaryDetail: Codable {
    let previousClose: PriceData?
    let regularMarketOpen: PriceData?
    let twoHundredDayAverage: PriceData?
    let trailingAnnualDividendYield: PriceData?
    let payoutRatio: PriceData?
    let volume24Hr: VolumeData?
    let regularMarketDayHigh: PriceData?
    let averageDailyVolume10Day: VolumeData?
    let regularMarketPreviousClose: PriceData?
    let fiftyDayAverage: PriceData?
    let trailingAnnualDividendRate: PriceData?
    let open: PriceData?
    let averageVolume10days: VolumeData?
    let expireDate: MarketTime?
    let yield: PriceData?
    let algorithm: String?
    let dividendRate: PriceData?
    let exDividendDate: MarketTime?
    let beta: PriceData?
    let circulatingSupply: VolumeData?
    let regularMarketDayLow: PriceData?
    let priceHint: PriceData?
    let currency: String?
    let regularMarketVolume: VolumeData?
    let lastMarket: String?
    let maxSupply: VolumeData?
    let openInterest: VolumeData?
    let marketCap: PriceData?
    let volumeAllCurrencies: VolumeData?
    let strikePrice: PriceData?
    let averageVolume: VolumeData?
    let priceToSalesTrailing12Months: PriceData?
    let dayLow: PriceData?
    let ask: PriceData?
    let volume: VolumeData?
    let fiftyTwoWeekHigh: PriceData?
    let forwardPE: PriceData?
    let maxAge: Int?
    let fromCurrency: String?
    let fiveYearAvgDividendYield: PriceData?
    let fiftyTwoWeekLow: PriceData?
    let bid: PriceData?
    let tradeable: Bool?
    let dividendYield: PriceData?
    let bidSize: VolumeData?
    let dayHigh: PriceData?
}

struct QuoteType: Codable {
    let exchange: String?
    let shortName: String?
    let longName: String?
    let exchangeTimezoneName: String?
    let exchangeTimezoneShortName: String?
    let isEsgPopulated: Bool?
    let gmtOffSetMilliseconds: String?
    let quoteType: String?
    let symbol: String?
    let messageBoardId: String?
    let market: String?
}

// MARK: - Common Data Types
struct PriceData: Codable {
    let raw: Double?
    let fmt: String?
}

struct VolumeData: Codable {
    let raw: Int?
    let fmt: String?
    let longFmt: String?
}

struct MarketTime: Codable {
    let raw: Int?
    let fmt: String?
}

// MARK: - Simplified Stock Model for UI
struct Stock: Identifiable, Hashable {
    let id = UUID()
    let symbol: String
    let shortName: String
    let longName: String?
    let price: Double
    let change: Double
    let changePercent: Double
    let volume: Int?
    let marketCap: Double?
    
    // Helper computed properties
    var formattedPrice: String {
        return String(format: "%.2f", price)
    }
    
    var formattedChange: String {
        let sign = change >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", change))"
    }
    
    var formattedChangePercent: String {
        let sign = changePercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", changePercent))%"
    }
    
    var isPositive: Bool {
        return change >= 0
    }
}

// MARK: - Model Extensions for Conversion
extension MarketResult {
    func toStock() -> Stock? {
        guard let symbol = symbol,
              let shortName = shortName,
              let currentPrice = regularMarketPrice?.raw,
              let previousClose = regularMarketPreviousClose?.raw else {
            return nil
        }
        
        // Calculate change and change percent
        let change = currentPrice - previousClose
        let changePercent = (change / previousClose) * 100
        
        return Stock(
            symbol: symbol,
            shortName: shortName,
            longName: shortName, // API doesn't provide longName, use shortName
            price: currentPrice,
            change: change,
            changePercent: changePercent,
            volume: nil, // Not provided in this endpoint
            marketCap: nil // Not provided in this endpoint
        )
    }
}

extension StockDetail {
    func toStock() -> Stock? {
        guard let symbol = price?.symbol ?? quoteType?.symbol,
              let shortName = price?.shortName ?? quoteType?.shortName,
              let currentPrice = price?.regularMarketPrice?.raw,
              let change = price?.regularMarketChange?.raw,
              let changePercent = price?.regularMarketChangePercent?.raw else {
            return nil
        }
        
        return Stock(
            symbol: symbol,
            shortName: shortName,
            longName: price?.longName ?? quoteType?.longName,
            price: currentPrice,
            change: change,
            changePercent: changePercent * 100, // Convert to percentage
            volume: price?.regularMarketVolume?.raw,
            marketCap: price?.marketCap?.raw
        )
    }
}
