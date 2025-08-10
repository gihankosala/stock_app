//
//  APIEndpoints.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation

// MARK: - API Error Types
enum APIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case networkError(Error)
    case serverError(Int)
    case rateLimitExceeded
    case unauthorized
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Failed to decode data: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let code):
            return "Server error with code: \(code)"
        case .rateLimitExceeded:
            return "API rate limit exceeded"
        case .unauthorized:
            return "Unauthorized access"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}

// MARK: - API Endpoints
struct APIEndpoints {
    static let baseURL = "https://apidojo-yahoo-finance-v1.p.rapidapi.com"
    
    struct Market {
        static let summary = "/market/v2/get-summary"
    }
    
    struct Stock {
        static func summary(symbol: String) -> String {
            return "/stock/v2/get-summary?symbol=\(symbol)"
        }
    }
}

// MARK: - API Configuration
struct APIConfig {
    static let rapidAPIKey = "60f16d5078msh35899d3e6aaa50ap11d35ajsn34f608664eff" // Replace with actual key
    static let rapidAPIHost = "apidojo-yahoo-finance-v1.p.rapidapi.com"
    
    static var headers: [String: String] {
        return [
            "X-RapidAPI-Key": rapidAPIKey,
            "X-RapidAPI-Host": rapidAPIHost
        ]
    }
}
