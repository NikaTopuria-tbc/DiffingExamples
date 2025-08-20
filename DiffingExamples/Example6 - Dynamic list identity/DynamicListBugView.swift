//
//  DynamicListBugView.swift
//  DiffingExamples
//
//  Created by Nika Topuria on 19.08.25.
//

import SwiftUI

// BUG: Complex dynamic lists with filtering/sorting lose item identity
struct DynamicListBugView: View {
    @State private var contacts = generateContacts()
    @State private var searchText = ""
    @State private var sortBy: SortOption = .name
    @State private var filterBy: FilterOption = .all
    @State private var isEditing = false
    
    enum SortOption: String, CaseIterable {
        case name = "Name"
        case lastSeen = "Last Seen"
        case status = "Status"
    }
    
    enum FilterOption: String, CaseIterable {
        case all = "All"
        case online = "Online"
        case offline = "Offline"
        case favorites = "Favorites"
    }
    
    var filteredAndSortedContacts: [Contact] {
        var result = contacts
        
        // Filter
        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        switch filterBy {
        case .all:
            break
        case .online:
            result = result.filter { $0.status == .online }
        case .offline:
            result = result.filter { $0.status == .offline }
        case .favorites:
            result = result.filter { $0.isFavorite }
        }
        
        // Sort
        switch sortBy {
        case .name:
            result.sort { $0.name < $1.name }
        case .lastSeen:
            result.sort { $0.lastSeen > $1.lastSeen }
        case .status:
            result.sort { $0.status.rawValue < $1.status.rawValue }
        }
        
        return result
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                Text("Dynamic List Bugs")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Total Contacts: \(contacts.count)")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                // Search
                TextField("Search contacts", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                // Controls
                HStack {
                    VStack(alignment: .leading) {
                        Text("Sort by:")
                            .font(.caption)
                        Picker("Sort", selection: $sortBy) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Filter:")
                            .font(.caption)
                        Picker("Filter", selection: $filterBy) {
                            ForEach(FilterOption.allCases, id: \.self) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
                
                HStack {
                    Button("Add Random Contact") {
                        withAnimation(.spring()) {
                            let newContact = generateRandomContact()
                            contacts.append(newContact)
                            print("✅ Added contact: \(newContact.name) (Total: \(contacts.count))")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    
                    Spacer()
                    
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .foregroundColor(isEditing ? .red : .blue)
                }
            }
            .padding()
            
            Divider()
            
            // BUG IS HERE: Using array enumeration instead of stable IDs
            List {
                ForEach(Array(filteredAndSortedContacts.enumerated()), id: \.offset) { index, contact in
                    ContactRowView(
                        contact: contact,
                        isEditing: isEditing,
                        onToggleFavorite: {
                            toggleFavorite(contact: contact)
                        },
                        onDelete: {
                            deleteContact(contact: contact)
                        }
                    )
                }
                .onMove(perform: isEditing ? moveContacts : nil)
            }
            .listStyle(PlainListStyle())
        }
    }
    
    private func toggleFavorite(contact: Contact) {
        withAnimation(.easeInOut(duration: 0.3)) {
            if let index = contacts.firstIndex(where: { $0.id == contact.id }) {
                contacts[index].isFavorite.toggle()
                print("❤️ Toggled favorite for: \(contacts[index].name) -> \(contacts[index].isFavorite)")
            }
        }
    }
    
    private func deleteContact(contact: Contact) {
        withAnimation(.spring()) {
            contacts.removeAll { $0.id == contact.id }
            print("🗑️ Deleted contact: \(contact.name) (Total: \(contacts.count))")
        }
    }
    
    private func moveContacts(from source: IndexSet, to destination: Int) {
        // BUG: Moving in filtered list doesn't work correctly
        var filteredContacts = filteredAndSortedContacts
        filteredContacts.move(fromOffsets: source, toOffset: destination)
        
        // This is broken logic - we're trying to sync back to the main array
        // but the indices don't match!
        contacts = filteredContacts
    }
}

struct ContactRowView: View {
    let contact: Contact
    let isEditing: Bool
    let onToggleFavorite: () -> Void
    let onDelete: () -> Void
    
    @State private var showingDetails = false
    @State private var expandedHeight: CGFloat = 60
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                // Status indicator
                Circle()
                    .fill(contact.status == .online ? Color.green : Color.gray)
                    .frame(width: 12, height: 12)
                    .animation(.easeInOut, value: contact.status)
                
                // Avatar
                Circle()
                    .fill(contact.avatarColor)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(contact.name.prefix(1)))
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                    )
                
                // Name and status
                VStack(alignment: .leading, spacing: 2) {
                    Text(contact.name)
                        .fontWeight(.medium)
                    
                    Text(contact.status.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Last seen
                VStack(alignment: .trailing, spacing: 2) {
                    Text(timeAgo(from: contact.lastSeen))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    // Favorite button
                    Button(action: onToggleFavorite) {
                        Image(systemName: contact.isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(contact.isFavorite ? .red : .gray)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                if isEditing {
                    Button(action: onDelete) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color.clear)
            .onTapGesture {
                withAnimation(.spring()) {
                    showingDetails.toggle()
                }
            }
            
            // BUG: Expandable details lose state when list reorders
            if showingDetails {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                    
                    HStack {
                        Text("Phone:")
                            .fontWeight(.medium)
                        Text(contact.phoneNumber)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    
                    HStack {
                        Text("Email:")
                            .fontWeight(.medium)
                        Text(contact.email)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    
                    HStack {
                        Text("Department:")
                            .fontWeight(.medium)
                        Text(contact.department)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    
                    // Expandable notes section
                    ExpandableNotesView(notes: contact.notes)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)),
                    removal: .opacity.combined(with: .move(edge: .bottom))
                ))
            }
        }
        .background(Color(.systemBackground))
    }
    
    private func timeAgo(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "Now"
        } else if interval < 3600 {
            return "\(Int(interval / 60))m ago"
        } else if interval < 86400 {
            return "\(Int(interval / 3600))h ago"
        } else {
            return "\(Int(interval / 86400))d ago"
        }
    }
}

struct ExpandableNotesView: View {
    let notes: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Notes:")
                    .fontWeight(.medium)
                
                Spacer()
                
                Button(isExpanded ? "Less" : "More") {
                    withAnimation(.easeInOut) {
                        isExpanded.toggle()
                    }
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            Text(notes)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(isExpanded ? nil : 2)
        }
    }
}

struct Contact {
    let id = UUID()
    let name: String
    let phoneNumber: String
    let email: String
    let department: String
    let notes: String
    var status: ContactStatus
    var isFavorite: Bool
    var lastSeen: Date
    var avatarColor: Color
}

enum ContactStatus: String, CaseIterable {
    case online = "Online"
    case offline = "Offline"
    case away = "Away"
    case busy = "Busy"
}

// Helper functions
func generateContacts() -> [Contact] {
    let names = ["Alice Johnson", "Bob Smith", "Carol Williams", "David Brown", "Emma Davis", "Frank Miller", "Grace Wilson", "Henry Moore", "Ivy Taylor", "Jack Anderson"]
    let departments = ["Engineering", "Design", "Marketing", "Sales", "HR", "Finance"]
    let statuses = ContactStatus.allCases
    let colors: [Color] = [.blue, .green, .orange, .purple, .red, .pink, .indigo, .teal]
    
    return names.enumerated().map { index, name in
        Contact(
            name: name,
            phoneNumber: "+1 555 \(String(format: "%03d", index * 123)) \(String(format: "%04d", index * 456))",
            email: "\(name.lowercased().replacingOccurrences(of: " ", with: "."))@company.com",
            department: departments[index % departments.count],
            notes: "This is a sample note for \(name). Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
            status: statuses[index % statuses.count],
            isFavorite: index % 3 == 0,
            lastSeen: Date().addingTimeInterval(-Double(index * 3600)),
            avatarColor: colors[index % colors.count]
        )
    }
}

func generateRandomContact() -> Contact {
    let firstNames = ["Alex", "Jordan", "Casey", "Morgan", "Riley", "Avery", "Quinn", "Sage", "River", "Rowan"]
    let lastNames = ["Chen", "Garcia", "Johnson", "Lee", "Kim", "Patel", "Rodriguez", "Singh", "Thompson", "White"]
    let departments = ["Engineering", "Design", "Marketing", "Sales", "HR", "Finance", "Operations", "Legal"]
    let colors: [Color] = [.blue, .green, .orange, .purple, .red, .pink, .indigo, .teal, .yellow, .cyan]
    
    let name = "\(firstNames.randomElement()!) \(lastNames.randomElement()!)"
    let id = Int.random(in: 1000...9999)
    
    return Contact(
        name: name,
        phoneNumber: "+1 555 \(String(format: "%03d", Int.random(in: 100...999))) \(String(format: "%04d", Int.random(in: 1000...9999)))",
        email: "\(name.lowercased().replacingOccurrences(of: " ", with: "."))@company.com",
        department: departments.randomElement()!,
        notes: "Randomly generated contact with some sample notes. This contact was added to demonstrate the dynamic list behavior.",
        status: ContactStatus.allCases.randomElement()!,
        isFavorite: Bool.random(),
        lastSeen: Date().addingTimeInterval(-Double.random(in: 0...86400)),
        avatarColor: colors.randomElement()!
    )
}

// Expected behavior:
// 1. Items should maintain their expanded state when filtering/sorting
// 2. Moving items should work correctly in filtered views
// 3. Animations should be smooth when items are added/removed/reordered
// Actual behavior:
// 1. Expanded details collapse when list changes
// 2. Moving items in filtered view breaks the data
// 3. List items lose identity causing jarring transitions
// Root cause: Using enumerated indices instead of stable contact IDs
