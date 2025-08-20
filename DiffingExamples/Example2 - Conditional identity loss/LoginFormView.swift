//
//  LoginFormView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//

import SwiftUI

// BUG: Views lose their state when switching between different view types
struct LoginFormView: View {
    @State private var selectedMode: InputMode = .simple
    @State private var showAdvanced = false
    
    enum InputMode: String, CaseIterable {
        case simple = "Simple"
        case styled = "Styled"
        case fancy = "Fancy"
    }
    
    var body: some View {
        VStack(spacing: 25) {
            Text("Input Mode Switcher")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Watch inputs lose their content when switching modes!")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            // Mode selector
            Picker("Mode", selection: $selectedMode) {
                ForEach(InputMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            
            Divider()
            
            // BUG 1: Different text input types lose content
            VStack(alignment: .leading, spacing: 8) {
                Text("Enter some text then switch modes:")
                    .font(.headline)
                
                // BUG IS HERE: Different view types for each mode
                switch selectedMode {
                case .simple:
                    SimpleTextInput()
                case .styled:
                    StyledTextInput()
                case .fancy:
                    FancyTextInput()
                }
            }
            
            Divider()
            
            // BUG 2: Counter loses state when switching display styles
            VStack(alignment: .leading, spacing: 8) {
                Text("Increment counter then switch modes:")
                    .font(.headline)
                
                Toggle("Show Advanced Counter", isOn: $showAdvanced)
                
                // BUG IS HERE: Different counter view types
                if showAdvanced {
                    AdvancedCounterView()
                } else {
                    BasicCounterView()
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

// Different text input implementations that lose state when switching
struct SimpleTextInput: View {
    @State private var text = ""
    
    var body: some View {
        VStack(alignment: .leading) {
            TextField("Type something...", text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Text("Simple mode - Character count: \(text.count)")
                .font(.caption)
                .foregroundColor(.blue)
        }
        .onAppear {
            print("SimpleTextInput appeared")
        }
    }
}

struct StyledTextInput: View {
    @State private var text = ""
    
    var body: some View {
        VStack(alignment: .leading) {
            TextField("Type something...", text: $text)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.blue, lineWidth: 2)
                )
            
            Text("Styled mode - Word count: \(text.split(separator: " ").count)")
                .font(.caption)
                .foregroundColor(.green)
        }
        .onAppear {
            print("StyledTextInput appeared")
        }
    }
}

struct FancyTextInput: View {
    @State private var text = ""
    @State private var isFocused = false
    
    var body: some View {
        VStack(alignment: .leading) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(
                        colors: [.purple.opacity(0.1), .blue.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(height: 50)
                
                TextField("Type something magical...", text: $text)
                    .padding(.horizontal)
            }
            
            HStack {
                Text("Fancy mode")
                    .font(.caption)
                    .foregroundColor(.purple)
                
                Spacer()
                
                Text("Length: \(text.count)")
                    .font(.caption)
                    .foregroundColor(.purple)
            }
        }
        .onAppear {
            print("FancyTextInput appeared")
        }
    }
}

// Different counter implementations that lose state when switching
struct BasicCounterView: View {
    @State private var count = 0
    
    var body: some View {
        VStack {
            HStack {
                Button("-") { count -= 1 }
                    .foregroundColor(.red)
                
                Text("\(count)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(width: 50)
                
                Button("+") { count += 1 }
                    .foregroundColor(.green)
            }
            
            Text("Basic Counter")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
        .onAppear {
            print("BasicCounterView appeared")
        }
    }
}

struct AdvancedCounterView: View {
    @State private var count = 0
    @State private var step = 1
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Advanced Counter")
                .font(.headline)
            
            Text("\(count)")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.purple)
            
            HStack {
                Button("- \(step)") { count -= step }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                
                Button("+ \(step)") { count += step }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            Stepper("Step: \(step)", value: $step, in: 1...10)
                .font(.caption)
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .cornerRadius(12)
        .onAppear {
            print("AdvancedCounterView appeared")
        }
    }
}

// Expected behavior: 
// 1. Text should persist when switching between input modes
// 2. Counter should keep its value when switching between basic/advanced
// Actual behavior: 
// 1. Text is lost because each mode creates a different view type
// 2. Counter resets because BasicCounterView and AdvancedCounterView are different types
// Root cause: SwiftUI treats different view types as completely different views
