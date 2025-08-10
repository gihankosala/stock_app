//
//  StockRowView.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import SwiftUI

struct StockRowView: View {
    let stock: Stock
    
    var body: some View {
        HStack(spacing: 12) {
            // Stock Info
            VStack(alignment: .leading, spacing: 4) {
                Text(stock.symbol)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(stock.shortName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Price Info
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(stock.formattedPrice)")
                    .font(.headline)
                    .fontWeight(.medium)
                
                HStack(spacing: 4) {
                    Image(systemName: stock.isPositive ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption2)
                    
                    Text(stock.formattedChange)
                        .font(.caption)
                        .fontWeight(.medium)
                    
                    Text("(\(stock.formattedChangePercent))")
                        .font(.caption)
                }
                .foregroundColor(stock.isPositive ? .green : .red)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Color(.systemBackground))
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 0) {
        StockRowView(stock: Stock(
            symbol: "AAPL",
            shortName: "Apple Inc.",
            longName: "Apple Inc.",
            price: 175.43,
            change: 2.15,
            changePercent: 1.24,
            volume: 45_678_900,
            marketCap: 2_750_000_000_000
        ))
        
        Divider()
        
        StockRowView(stock: Stock(
            symbol: "TSLA",
            shortName: "Tesla Inc.",
            longName: "Tesla, Inc.",
            price: 208.91,
            change: -5.67,
            changePercent: -2.64,
            volume: 78_901_234,
            marketCap: 665_000_000_000
        ))
    }
    .previewLayout(.sizeThatFits)
}
