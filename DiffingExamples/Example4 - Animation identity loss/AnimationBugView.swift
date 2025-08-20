//
//  AnimationBugView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//

import SwiftUI

// BUG: Animations get interrupted and broken by view identity changes
struct AnimationBugView: View {
    @State private var isAnimating = false
    @State private var showRedCircle = true
    @State private var triggerBreak = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                Text("Animation Breaking Demo")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("These animations will break mid-animation when view identity changes!")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                // BUG 1: Animation breaks mid-animation
                VStack(spacing: 20) {
                    Text("Bug 1: Animation Interruption")
                        .font(.headline)
                    
                    Text("1. Click 'Start Animation'\n2. WHILE animating, click 'Break Animation'")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 20) {
                        Button("Start Animation") {
                            withAnimation(.linear(duration: 3.0)) {
                                isAnimating = true
                            }
                            
                            // Reset after animation
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                isAnimating = false
                            }
                        }
                        .disabled(isAnimating)
                        
                        Button("Break Animation") {
                            triggerBreak.toggle()
                        }
                        .disabled(!isAnimating)
                    }
                    
                    // BUG IS HERE: Different view types break ongoing animation
                    if triggerBreak {
                        BrokenAnimationView(isAnimating: isAnimating)
                    } else {
                        NormalAnimationView(isAnimating: isAnimating)
                    }
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
                
                // BUG 2: Moving circle loses animation state
                VStack(spacing: 20) {
                    Text("Bug 2: Moving Animation Loss")
                        .font(.headline)
                    
                    Text("1. Start the circle moving\n2. Change color while it's moving")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    Button("Switch Color (Watch Position Reset)") {
                        showRedCircle.toggle()
                    }
                    
                    // BUG IS HERE: Different circle types lose position mid-animation
                    if showRedCircle {
                        MovingRedCircle()
                    } else {
                        MovingBlueCircle()
                    }
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                
                // BUG 3: Counter animation breaks with list changes
                AnimationListBugView()
                
                Spacer()
            }
            .padding()
        }
    }
}

struct NormalAnimationView: View {
    let isAnimating: Bool
    
    var body: some View {
        Rectangle()
            .fill(Color.blue)
            .frame(width: 50, height: 50)
            .offset(x: isAnimating ? 150 : -150)
            .onAppear {
                print("NormalAnimationView appeared")
            }
    }
}

struct BrokenAnimationView: View {
    let isAnimating: Bool
    
    var body: some View {
        Circle()
            .fill(Color.red)
            .frame(width: 50, height: 50)
            .offset(x: isAnimating ? 150 : -150)
            .onAppear {
                print("BrokenAnimationView appeared - animation state lost!")
            }
    }
}

struct MovingRedCircle: View {
    @State private var position: CGFloat = -100
    
    var body: some View {
        Circle()
            .fill(Color.red)
            .frame(width: 40, height: 40)
            .offset(x: position)
            .onAppear {
                withAnimation(.linear(duration: 4).repeatForever(autoreverses: true)) {
                    position = 100
                }
                print("MovingRedCircle appeared - starting new animation")
            }
    }
}

struct MovingBlueCircle: View {
    @State private var position: CGFloat = -100
    
    var body: some View {
        Circle()
            .fill(Color.blue)
            .frame(width: 40, height: 40)
            .offset(x: position)
            .onAppear {
                withAnimation(.linear(duration: 4).repeatForever(autoreverses: true)) {
                    position = 100
                }
                print("MovingBlueCircle appeared - starting new animation")
            }
    }
}

struct AnimationListBugView: View {
    @State private var items = [1, 2, 3]
    @State private var nextId = 4
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Bug 3: List Animation Breaks")
                .font(.headline)
            
            Text("1. Make items bounce\n2. Add/remove items while bouncing")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            HStack {
                Button("Add Item") {
                    withAnimation(.spring()) {
                        items.append(nextId)
                        nextId += 1
                    }
                }
                
                Button("Remove Last") {
                    withAnimation(.spring()) {
                        if !items.isEmpty {
                            items.removeLast()
                        }
                    }
                }
            }
            
            // BUG IS HERE: Using indices as ID breaks animations
            HStack(spacing: 10) {
                ForEach(0..<items.count, id: \.self) { index in
                    BouncingItemView(number: items[index])
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(12)
    }
}

struct BouncingItemView: View {
    let number: Int
    @State private var isBouncing = false
    @State private var bounceOffset: CGFloat = 0
    
    var body: some View {
        Text("\(number)")
            .font(.title2)
            .fontWeight(.bold)
            .frame(width: 40, height: 40)
            .background(Color.purple)
            .foregroundColor(.white)
            .cornerRadius(8)
            .offset(y: bounceOffset)
            .onTapGesture {
                if !isBouncing {
                    isBouncing = true
                    withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                        bounceOffset = -20
                    }
                } else {
                    isBouncing = false
                    withAnimation(.easeInOut(duration: 0.2)) {
                        bounceOffset = 0
                    }
                }
            }
            .onAppear {
                print("BouncingItemView \(number) appeared - bounce state lost!")
            }
    }
}

// Expected behavior:
// 1. Animations should continue smoothly even when triggering view changes
// 2. Moving circles should maintain their position when changing color
// 3. Bouncing items should keep bouncing when list changes
// Actual behavior:
// 1. Animation resets to start position when view type changes
// 2. Circle jumps back to start position when recreated
// 3. Bouncing stops and items jump to wrong positions
// Root cause: Different view types break animation continuity and lose @State
