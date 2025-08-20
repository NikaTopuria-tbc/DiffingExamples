//
//  ContentView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedBug = 1

    var body: some View {
        VStack(spacing: 0) {
            // Header with bug selector
            VStack(spacing: 10) {
                Text("SwiftUI Debugging Challenge")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Find and fix the diffing algorithm bugs")
                    .font(.caption)
                    .foregroundColor(.secondary)

                // Picker for selecting bugs - using Menu for 6 options
                Menu {
                    Button("Example 1: Unstable ID") { selectedBug = 1 }
                    Button("Example 2: Identity Loss") { selectedBug = 2 }
                    Button("Example 3: Lifecycle Bug") { selectedBug = 3 }
                    Button("Example 4: Animation Bug") { selectedBug = 4 }
                    Button("Example 5: Struct Equality") { selectedBug = 5 }
                    Button("Example 6: Dynamic List") { selectedBug = 6 }
                } label: {
                    HStack {
                        Image(systemName: bugIcon)
                        Text(bugTitle)
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                }
                .padding(.horizontal)
            }
            .padding()
            .background(Color(UIColor.systemBackground))
            .shadow(radius: 2)

            // Bug description card
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: bugIcon)
                        .foregroundColor(.orange)
                    Text(bugTitle)
                        .font(.headline)
                    Spacer()
                    Text("Bug #\(selectedBug)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Text(bugDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(10)
            .padding()

            Divider()

            // Bug view container
            ScrollView {
                Group {
                    switch selectedBug {
                    case 1:
                        TodoListView()
                    case 2:
                        LoginFormView()
                    case 3:
                        ObservableLifecycleBugView()
                    case 4:
                        AnimationBugView()
                    case 5:
                        StructEqualityBugView()
                    case 6:
                        DynamicListBugView()
                    default:
                        Text("Select a bug to debug")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(UIColor.secondarySystemBackground))
    }

    var bugIcon: String {
        switch selectedBug {
        case 1: return "ant.fill"
        case 2: return "lock.shield.fill"
        case 3: return "gearshape.2.fill"
        case 4: return "wand.and.stars"
        case 5: return "equal.circle.fill"
        case 6: return "list.bullet.indent"
        default: return "ladybug.fill"
        }
    }

    var bugTitle: String {
        switch selectedBug {
        case 1: return "ForEach Identity Crisis"
        case 2: return "View Type Identity Loss"
        case 3: return "Observable Object Lifecycle"
        case 4: return "Animation Identity Loss"
        case 5: return "Struct Equality Issues"
        case 6: return "Dynamic List Identity"
        default: return "Unknown Bug"
        }
    }

    var bugDescription: String {
        switch selectedBug {
        case 1:
            return "Toggle states randomly reset when adding or removing items. The ForEach loop might not be tracking view identity correctly."
        case 2:
            return "Text inputs and counters lose their content/values when switching between different view types. Each mode creates a different view identity."
        case 3:
            return "Counter mysteriously resets when changing the parent's color. Investigate the observable object's lifecycle management."
        case 4:
            return "Ongoing animations get interrupted and jump to wrong positions when view identity changes mid-animation. Moving elements reset to start positions."
        case 5:
            return "Tap 'Force Refresh' and watch console spam! Views re-render unnecessarily because structs with Date/UUID fields can't be efficiently compared without Equatable."
        case 6:
            return "Add contacts, expand details, then filter/sort. Watch how expanded details collapse and items lose their states due to unstable list identifiers."
        default:
            return "Select a bug to see its description"
        }
    }
}

#Preview {
    ContentView()
}
