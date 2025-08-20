//
//  ObservableLifecycleBugView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//

import SwiftUI
import Combine

// BUG: Counter resets unexpectedly when parent view updates
struct ObservableLifecycleBugView: View {
    @State private var colorIndex = 0
    let colors: [Color] = [.blue, .green, .red, .orange, .purple]
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Parent View Color")
                .font(.headline)
            
            Rectangle()
                .fill(colors[colorIndex])
                .frame(height: 100)
                .onTapGesture {
                    colorIndex = (colorIndex + 1) % colors.count
                }
            
            Text("Tap rectangle to change color")
                .font(.caption)
                .foregroundColor(.gray)
            
            Divider()
            
            // BUG IS HERE: Child view gets recreated with parent updates  
            CounterView(backgroundColor: colors[colorIndex])
            
            // ADDITIONAL BUG: Settings view loses state
            if colorIndex > 2 {
                SettingsView()
                // Missing stable identity - recreated each time
            }
        }
        .padding()
    }
}

struct CounterView: View {
    let backgroundColor: Color
    // BUG: Should be @StateObject, not @ObservedObject
    @ObservedObject var counter = Counter()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Counter View")
                .font(.headline)
            
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(backgroundColor.opacity(0.3))
                    .frame(height: 100)
                
                VStack {
                    Text("\(counter.value)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Taps: \(counter.tapCount)")
                        .font(.caption)
                }
            }
            
            HStack(spacing: 20) {
                Button("Decrement") {
                    counter.decrement()
                }
                
                Button("Increment") {
                    counter.increment()
                }
            }
        }
    }
}

class Counter: ObservableObject {
    @Published var value = 0
    @Published var tapCount = 0
    
    init() {
        print("Counter initialized")
    }
    
    func increment() {
        value += 1
        tapCount += 1
    }
    
    func decrement() {
        value -= 1
        tapCount += 1
    }
}

struct SettingsView: View {
    @State private var isNotificationsEnabled = true
    @State private var selectedTheme = "Dark"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Settings")
                .font(.headline)
            
            Toggle("Notifications", isOn: $isNotificationsEnabled)
            
            Picker("Theme", selection: $selectedTheme) {
                Text("Light").tag("Light")
                Text("Dark").tag("Dark")
                Text("Auto").tag("Auto")
            }
            .pickerStyle(SegmentedPickerStyle())
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

// Expected behavior: Counter should maintain its value when parent color changes
// Actual behavior: Counter resets to 0 whenever the rectangle color changes
// Root cause: Using @ObservedObject instead of @StateObject for owned objects
