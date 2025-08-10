//
//  StockListView.swift
//  stocksapp
//
//  Created by Gihan Abeyratne 
//

import SwiftUI

struct StockListView: View {
    @StateObject private var viewModel = StockListViewModel()
    @State private var selectedStock: Stock?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                SearchBar(text: $viewModel.searchText)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                
                // Content
                if viewModel.isLoading && viewModel.stocks.isEmpty {
                    LoadingView()
                } else if let errorMessage = viewModel.errorMessage, viewModel.stocks.isEmpty {
                    ErrorView(message: errorMessage) {
                        viewModel.retryLoading()
                    }
                } else {
                    stockListContent
                }
            }
            .navigationTitle("Stocks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    lastUpdateView
                }
            }
            .onAppear {
                viewModel.onAppear()
            }
            .onDisappear {
                viewModel.onDisappear()
            }
            .refreshable {
                viewModel.refreshStocks()
            }
        }
        .sheet(item: $selectedStock) { stock in
            StockDetailView(stock: stock)
        }
    }
    
    // MARK: - Subviews
    
    private var stockListContent: some View {
        VStack(spacing: 0) {
            // Search Results Info
            if viewModel.isSearching {
                searchResultsHeader
            }
            
            // Stock List
            List(viewModel.filteredStocks) { stock in
                StockRowView(stock: stock)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedStock = stock
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
            }
            .listStyle(PlainListStyle())
            .overlay {
                if viewModel.filteredStocks.isEmpty && viewModel.isSearching {
                    noSearchResultsView
                }
            }
        }
    }
    
    private var searchResultsHeader: some View {
        HStack {
            Text("\(viewModel.searchResultsCount) result\(viewModel.searchResultsCount == 1 ? "" : "s")")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
    
    private var noSearchResultsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            
            Text("No results for \"\(viewModel.searchText)\"")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Try a different search term")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }
    
    private var lastUpdateView: some View {
        VStack(alignment: .trailing, spacing: 2) {
            if viewModel.isRefreshing {
                ProgressView()
                    .scaleEffect(0.8)
            } else {
                Image(systemName: "clock")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Text(viewModel.formattedLastUpdateTime)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Supporting Views

struct SearchBar: View {
    @Binding var text: String
    @State private var isEditing = false
    
    var body: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search stocks...", text: $text)
                    .onTapGesture {
                        isEditing = true
                    }
                
                if !text.isEmpty {
                    Button(action: {
                        text = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(8)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            if isEditing {
                Button("Cancel") {
                    isEditing = false
                    text = ""
                    hideKeyboard()
                }
                .foregroundColor(.blue)
                .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isEditing)
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Loading stocks...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Something went wrong")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Try Again") {
                retryAction()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

// MARK: - Stock Detail View
struct StockDetailView: View {
    let initialStock: Stock
    @StateObject private var viewModel: StockDetailViewModel
    @Environment(\.presentationMode) var presentationMode
    
    init(stock: Stock) {
        self.initialStock = stock
        self._viewModel = StateObject(wrappedValue: StockDetailViewModel(stock: stock))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Stock Header
                    stockHeader
                    
                    // Price Information Card
                    priceInfoCard
                    
                    // Key Metrics Card
                    keyMetricsCard
                    
                    // Last Update Info
                    lastUpdateInfo
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(viewModel.stockSymbol)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    refreshButton
                }
            }
            .onAppear {
                viewModel.onAppear()
            }
            .onDisappear {
                viewModel.onDisappear()
            }
            .overlay {
                if viewModel.isLoading && viewModel.stock == nil {
                    LoadingView()
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var stockHeader: some View {
        VStack(spacing: 8) {
            Text(viewModel.stockSymbol)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(viewModel.stockName)
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var priceInfoCard: some View {
        VStack(spacing: 16) {
            // Current Price
            if let stock = viewModel.stock {
                VStack(spacing: 8) {
                    Text("$\(stock.formattedPrice)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                    
                    HStack(spacing: 8) {
                        Image(systemName: stock.changeIcon)
                            .font(.headline)
                        
                        Text(stock.formattedChange)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("(\(stock.formattedChangePercent))")
                            .font(.title2)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(stock.changeColor)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var keyMetricsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Key Metrics")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                if let stock = viewModel.stock {
                    // Previous Close
                    MetricView(
                        title: "Previous Close",
                        value: "$\(String(format: "%.2f", stock.price - stock.change))"
                    )
                    
                    // Volume
                    MetricView(
                        title: "Volume",
                        value: stock.formattedVolume
                    )
                    
                    // Market Cap
                    if let marketCap = stock.marketCap {
                        MetricView(
                            title: "Market Cap",
                            value: "$\(marketCap.formattedLargeNumber)"
                        )
                    }
                    
                    // Day Range (calculated)
                    MetricView(
                        title: "Day Range",
                        value: "~$\(String(format: "%.2f", stock.price * 0.98)) - $\(String(format: "%.2f", stock.price * 1.02))"
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var lastUpdateInfo: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "clock")
                    .foregroundColor(.secondary)
                
                Text("Last updated: \(viewModel.formattedLastUpdateTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let errorMessage = viewModel.errorMessage {
                HStack {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.orange)
                    
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.orange)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 4)
                
                Button("Retry") {
                    viewModel.retryLoading()
                }
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    private var refreshButton: some View {
        Button(action: {
            viewModel.refreshStock()
        }) {
            Image(systemName: "arrow.clockwise")
                .font(.system(size: 16, weight: .medium))
        }
        .disabled(viewModel.isLoading)
    }
}

// MARK: - Metric View Component
struct MetricView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Helper Extensions
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Preview
#Preview {
    StockListView()
}
