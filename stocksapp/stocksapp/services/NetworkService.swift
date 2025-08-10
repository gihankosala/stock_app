//
//  NetworkService.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation

// MARK: - Network Service Protocol
protocol NetworkServiceProtocol {
    func request<T: Codable>(
        endpoint: String,
        responseType: T.Type,
        parameters: [String: Any]?
    ) async throws -> T
}

// MARK: - Network Service Implementation
class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func request<T: Codable>(
        endpoint: String,
        responseType: T.Type,
        parameters: [String: Any]? = nil
    ) async throws -> T {
        
        // Construct URL
        guard let url = constructURL(endpoint: endpoint, parameters: parameters) else {
            throw APIError.invalidURL
        }
        
        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        // Add headers
        for (key, value) in APIConfig.headers {
            request.addValue(value, forHTTPHeaderField: key)
        }
        
        do {
            // Perform request
            let (data, response) = try await session.data(for: request)
            
            // Check response status
            if let httpResponse = response as? HTTPURLResponse {
                try validateResponse(httpResponse)
            }
            
            // Decode response
            return try decodeResponse(data: data, responseType: responseType)
            
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Private Helper Methods
    private func constructURL(endpoint: String, parameters: [String: Any]?) -> URL? {
        var components = URLComponents(string: APIEndpoints.baseURL + endpoint)
        
        if let parameters = parameters {
            components?.queryItems = parameters.map { key, value in
                URLQueryItem(name: key, value: "\(value)")
            }
        }
        
        return components?.url
    }
    
    private func validateResponse(_ response: HTTPURLResponse) throws {
        switch response.statusCode {
        case 200...299:
            break
        case 401:
            throw APIError.unauthorized
        case 429:
            throw APIError.rateLimitExceeded
        default:
            throw APIError.serverError(response.statusCode)
        }
    }
    
    private func decodeResponse<T: Codable>(data: Data, responseType: T.Type) throws -> T {
        guard !data.isEmpty else {
            throw APIError.noData
        }
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(responseType, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
}
