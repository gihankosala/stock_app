//
//  DIContainer.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import Foundation
import Swinject

class DIContainer {
    static let shared = DIContainer()
    private let container = Container()
    
    private init() {
        registerServices()
    }
    
    private func registerServices() {
        // Register NetworkService
        container.register(NetworkServiceProtocol.self) { _ in
            NetworkService()
        }.inObjectScope(.container)
        
        // Register StockAPIService
        container.register(StockAPIServiceProtocol.self) { resolver in
            StockAPIService(networkService: resolver.resolve(NetworkServiceProtocol.self)!)
        }.inObjectScope(.container)
    }
    
    func resolve<T>(_ serviceType: T.Type) -> T {
        guard let service = container.resolve(serviceType) else {
            fatalError("Could not resolve service of type \(serviceType)")
        }
        return service
    }
}

// Extension for easy access in SwiftUI
extension DIContainer {
    var stockAPIService: StockAPIServiceProtocol {
        resolve(StockAPIServiceProtocol.self)
    }
}
