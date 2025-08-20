//
//  StructEqualityBugView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//

import SwiftUI

// BUG: Custom structs without Equatable cause unnecessary re-renders and performance issues
struct StructEqualityBugView: View {
    @State private var refreshCounter = 0
    @State private var forceRerender = false
    @State private var userPreferences = UserPreferences(
        theme: "Dark",
        fontSize: 16,
        notifications: true,
        metadata: ["lastLogin": Date().timeIntervalSince1970]
    )
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Struct Equality Performance Bugs")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 10) {
                Text("Refresh count: \(refreshCounter)")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("Watch console for re-render spam!")
                    .font(.caption)
                    .foregroundColor(.red)
                    .fontWeight(.bold)
            }
            
            Button("Force Refresh (Watch Console!)") {
                refreshCounter += 1
                forceRerender.toggle() // This forces all views to re-evaluate
            }
            
            // Use the forceRerender state to make views depend on it
            Group {
                // BUG 1: UserProfile without Equatable causes unnecessary re-renders
                ProfileCardView(profile: generateUserProfile(force: forceRerender)) // BUG: New struct every time!
                
                Divider()
                
                // BUG 2: ChartData struct causes performance issues
                ChartView(data: generateChartData(force: forceRerender))
                
                Divider()
                
                // BUG 3: Complex nested struct hierarchy
                ProductGridView(products: generateProducts(force: forceRerender))
            }
            .id(refreshCounter) // This forces complete re-render when counter changes
            
            Spacer()
        }
        .padding()
    }
    
    // BUG: Function creates new data on every re-render
    private func generateUserProfile(force: Bool = false) -> UserProfile {
        print("🔥 generateUserProfile called (force: \(force))")
        return UserProfile(
            name: "John Doe",
            avatar: "person.circle", 
            stats: UserStats(posts: 42, followers: 1337, following: 284),
            settings: userPreferences,
            lastSeen: Date(), // BUG: Creates new Date each time!
            sessionId: UUID().uuidString // BUG: New UUID each time!
        )
    }
    
    private func generateChartData(force: Bool = false) -> [ChartDataPoint] {
        print("🔥 generateChartData called (force: \(force))")
        // BUG: Creates new metadata with timestamps each time
        return [
            ChartDataPoint(label: "Jan", value: 45, color: .blue, metadata: ChartMetadata(category: "sales", region: "north", timestamp: Date())),
            ChartDataPoint(label: "Feb", value: 67, color: .green, metadata: ChartMetadata(category: "sales", region: "south", timestamp: Date())),
            ChartDataPoint(label: "Mar", value: 23, color: .red, metadata: ChartMetadata(category: "sales", region: "east", timestamp: Date())),
            ChartDataPoint(label: "Apr", value: 89, color: .orange, metadata: ChartMetadata(category: "sales", region: "west", timestamp: Date()))
        ]
    }
    
    private func generateProducts(force: Bool = false) -> [Product] {
        print("🔥 generateProducts called (force: \(force))")
        return [
            Product(
                id: 1,
                name: "iPhone",
                price: 999.99,
                details: ProductDetails(
                    description: "Latest iPhone",
                    specs: ["5G", "128GB", "12MP Camera"],
                    reviews: generateReviews()
                ),
                availability: ProductAvailability(inStock: true, quantity: 50, estimatedDelivery: Date())
            ),
            Product(
                id: 2,
                name: "MacBook",
                price: 1299.99,
                details: ProductDetails(
                    description: "MacBook Pro",
                    specs: ["M1 Chip", "16GB RAM", "512GB SSD"],
                    reviews: generateReviews()
                ),
                availability: ProductAvailability(inStock: false, quantity: 0, estimatedDelivery: Date())
            )
        ]
    }
    
    private func generateReviews() -> [Review] {
        // BUG: New timestamps each time
        return [
            Review(rating: 5, comment: "Great product!", author: "User1", date: Date(), reviewId: UUID()),
            Review(rating: 4, comment: "Good value", author: "User2", date: Date(), reviewId: UUID())
        ]
    }
}

// BUG: Missing Equatable conformance
struct UserProfile {
    let name: String
    let avatar: String
    let stats: UserStats
    let settings: UserPreferences
    let lastSeen: Date
    let sessionId: String // BUG: Changes every time
}

// BUG: Missing Equatable conformance
struct UserStats {
    let posts: Int
    let followers: Int
    let following: Int
}

// BUG: Missing Equatable conformance
struct UserPreferences {
    let theme: String
    let fontSize: Int
    let notifications: Bool
    let metadata: [String: Double]
}

struct ProfileCardView: View {
    let profile: UserProfile
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: profile.avatar)
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text(profile.name)
                .font(.title2)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                StatView(title: "Posts", value: profile.stats.posts)
                StatView(title: "Followers", value: profile.stats.followers)
                StatView(title: "Following", value: profile.stats.following)
            }
            
            Text("Last seen: \(DateFormatter.shortTime.string(from: profile.lastSeen))")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .onAppear {
            print("🔴 ProfileCardView RE-RENDERED! (Should only happen once)")
        }
    }
}

struct StatView: View {
    let title: String
    let value: Int
    
    var body: some View {
        VStack {
            Text("\(value)")
                .font(.headline)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// BUG: Missing Equatable conformance
struct ChartDataPoint {
    let label: String
    let value: Double
    let color: Color
    let metadata: ChartMetadata
}

// BUG: Missing Equatable conformance
struct ChartMetadata {
    let category: String
    let region: String
    let timestamp: Date // BUG: Always different
}

struct ChartView: View {
    let data: [ChartDataPoint]
    
    var body: some View {
        VStack {
            Text("Sales Chart")
                .font(.headline)
            
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(0..<data.count, id: \.self) { index in
                    VStack {
                        Rectangle()
                            .fill(data[index].color)
                            .frame(width: 40, height: CGFloat(data[index].value))
                        
                        Text(data[index].label)
                            .font(.caption)
                    }
                }
            }
            .frame(height: 120)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
        .onAppear {
            print("🔴 ChartView RE-RENDERED! (Should only happen once)")
        }
    }
}

// BUG: Complex nested structs without Equatable
struct Product {
    let id: Int
    let name: String
    let price: Double
    let details: ProductDetails
    let availability: ProductAvailability
}

struct ProductDetails {
    let description: String
    let specs: [String]
    let reviews: [Review]
}

struct ProductAvailability {
    let inStock: Bool
    let quantity: Int
    let estimatedDelivery: Date
}

struct Review {
    let rating: Int
    let comment: String
    let author: String
    let date: Date
    let reviewId: UUID // BUG: Always different
}

struct ProductGridView: View {
    let products: [Product]
    
    var body: some View {
        VStack {
            Text("Products")
                .font(.headline)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(0..<products.count, id: \.self) { index in
                    ProductCardView(product: products[index])
                }
            }
        }
        .onAppear {
            print("🔴 ProductGridView RE-RENDERED! (Should only happen once)")
        }
    }
}

struct ProductCardView: View {
    let product: Product
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(product.name)
                .font(.headline)
                .lineLimit(1)
            
            Text("$\(product.price, specifier: "%.2f")")
                .font(.subheadline)
                .foregroundColor(.green)
            
            Text(product.details.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Circle()
                    .fill(product.availability.inStock ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                
                Text(product.availability.inStock ? "In Stock" : "Out of Stock")
                    .font(.caption)
                
                Spacer()
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(8)
        .shadow(radius: 2)
        .onAppear {
            print("🔴 ProductCardView for \(product.name) RE-RENDERED!")
        }
    }
}

extension DateFormatter {
    static let shortTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

// Expected behavior: Views should only re-render when their data actually changes
// Actual behavior: Views re-render constantly because structs are compared by value
// but without Equatable, SwiftUI can't efficiently determine if they've actually changed
// Root cause: Missing Equatable conformance on custom structs
