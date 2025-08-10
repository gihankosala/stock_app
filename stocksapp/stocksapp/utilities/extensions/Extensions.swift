//
//  Extensions.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import SwiftUI
import Foundation

// MARK: - Double Extensions
extension Double {
    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: self)) ?? String(format: "%.2f", self)
    }
    
    var formattedChange: String {
        let sign = self >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", self))"
    }
    
    var formattedPercentage: String {
        let sign = self >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", self))%"
    }
    
    var formattedLargeNumber: String {
        let billion = 1_000_000_000.0
        let million = 1_000_000.0
        let thousand = 1_000.0
        
        if self >= billion {
            return String(format: "%.1fB", self / billion)
        } else if self >= million {
            return String(format: "%.1fM", self / million)
        } else if self >= thousand {
            return String(format: "%.1fK", self / thousand)
        } else {
            return String(format: "%.0f", self)
        }
    }
}

// MARK: - Color Extensions
extension Color {
    static let stockGreen = Color.green
    static let stockRed = Color.red
    
    // Custom colors for stock app
    static let positiveGreen = Color(red: 0.0, green: 0.7, blue: 0.0)
    static let negativeRed = Color(red: 0.8, green: 0.0, blue: 0.0)
    
    // Background colors
    static let listBackground = Color(.systemGroupedBackground)
    static let cardBackground = Color(.systemBackground)
}

// MARK: - Date Extensions
extension Date {
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        formatter.dateStyle = .none
        return formatter.string(from: self)
    }
    
    var formattedDateTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .short
        return formatter.string(from: self)
    }
    
    var timeAgo: String {
        let now = Date()
        let interval = now.timeIntervalSince(self)
        
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)m ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)h ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days)d ago"
        }
    }
}

// MARK: - String Extensions
extension String {
    var isValidSymbol: Bool {
        return !isEmpty && allSatisfy { $0.isLetter || $0.isNumber || $0 == "=" || $0 == "-" }
    }
    
    func highlightedText(searchText: String) -> AttributedString {
        guard !searchText.isEmpty else {
            return AttributedString(self)
        }
        
        var attributedString = AttributedString(self)
        
        if let range = self.range(of: searchText, options: .caseInsensitive) {
            let nsRange = NSRange(range, in: self)
            if let attributedRange = Range<AttributedString.Index>(nsRange, in: attributedString) {
                attributedString[attributedRange].backgroundColor = .yellow.opacity(0.3)
            }
        }
        
        return attributedString
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .background(Color.cardBackground)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    func stockChangeColor(isPositive: Bool) -> some View {
        self.foregroundColor(isPositive ? .positiveGreen : .negativeRed)
    }
}

// MARK: - Int Extensions
extension Int {
    var formattedVolume: String {
        let billion = 1_000_000_000
        let million = 1_000_000
        let thousand = 1_000
        
        if self >= billion {
            return String(format: "%.1fB", Double(self) / Double(billion))
        } else if self >= million {
            return String(format: "%.1fM", Double(self) / Double(million))
        } else if self >= thousand {
            return String(format: "%.1fK", Double(self) / Double(thousand))
        } else {
            return "\(self)"
        }
    }
}

// MARK: - Stock Extensions
extension Stock {
    var changeColor: Color {
        return isPositive ? .positiveGreen : .negativeRed
    }
    
    var changeIcon: String {
        return isPositive ? "arrow.up.right" : "arrow.down.right"
    }
    
    var displayName: String {
        return shortName.isEmpty ? symbol : shortName
    }
    
    var formattedMarketCap: String {
        guard let marketCap = marketCap else { return "N/A" }
        return marketCap.formattedLargeNumber
    }
    
    var formattedVolume: String {
        guard let volume = volume else { return "N/A" }
        return volume.formattedVolume
    }
}
