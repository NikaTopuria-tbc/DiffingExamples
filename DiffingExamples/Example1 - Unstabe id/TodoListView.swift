//
//  TodoListView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//


import SwiftUI

// BUG: Items randomly reset their toggle states when adding/removing items
struct TodoListView: View {
    @State private var todos = [
        TodoItem(text: "Learn SwiftUI"),
        TodoItem(text: "Debug diffing issues"),
        TodoItem(text: "Master view identity")
    ]
    @State private var newTodoText = ""
    
    var body: some View {
        VStack {
            // BUG IS HERE: Using array indices as identifiers
            List {
                ForEach(0..<todos.count, id: \.self) { index in
                    HStack {
                        Circle()
                            .fill(todos[index].priority.color)
                            .frame(width: 8, height: 8)
                        
                        Text(todos[index].text)
                            .strikethrough(todos[index].isCompleted)
                        
                        Spacer()
                        
                        // ADDITIONAL BUG: Priority picker loses selection
                        Picker("Priority", selection: $todos[index].priority) {
                            ForEach(Priority.allCases, id: \.self) { priority in
                                Text(priority.rawValue).tag(priority)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(width: 80)
                        
                        Toggle("", isOn: $todos[index].isCompleted)
                            .labelsHidden()
                    }
                    .padding(.vertical, 2)
                }
                .onDelete(perform: deleteTodo)
            }
            
            HStack {
                TextField("New todo", text: $newTodoText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Add") {
                    if !newTodoText.isEmpty {
                        todos.append(TodoItem(text: newTodoText))
                        newTodoText = ""
                    }
                }
            }
            .padding()
        }
    }
    
    func deleteTodo(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
    }
}

struct TodoItem {
    let id = UUID()
    let text: String
    var isCompleted = false
    var priority: Priority = .medium
    var createdAt = Date()
}

enum Priority: String, CaseIterable {
    case low = "Low"
    case medium = "Medium" 
    case high = "High"
    
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

// Expected behavior: Toggle states should persist when adding/removing items
// Actual behavior: Toggle states get mixed up or reset
// Root cause: Using array indices instead of stable identifiers