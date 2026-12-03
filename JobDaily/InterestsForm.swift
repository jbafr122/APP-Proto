//
//  InterestsForm.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  The interest chips, shared by onboarding step 3 (YourInterests) and Profile > Job interests.
//  Every interest is a yellow chip with an X; the white "+ Add" chip at the end turns into a text field.
//  Chips wrap by word length using FlowLayout

import SwiftUI

struct InterestsForm: View {
    let profile: UserProfile // profile.interests starts with UserProfile.defaultInterests

    @State private var showDuplicateAlert = false
    @State private var duplicateText: String = "" // What the user tried to add again
    @State private var isAdding = false // True while the "+ Add" chip is showing its text field
    @State private var searchText: String = ""
    @FocusState private var addFieldFocused: Bool

    var body: some View {
        // Each row fits as many chips as their text allows, then wraps
        FlowLayout {
            ForEach(profile.interests, id: \.self) { interest in
                Chip(title: interest) {
                    deleteItem(interest)
                }
            }
            addChip
        }
        .animation(.easeInOut(duration: 0.2), value: profile.interests)
        .alert("Duplicate Text", isPresented: $showDuplicateAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("'\(duplicateText)' is already added.")
        }
    }

    // The white "+ Add" chip, or a chip-shaped text field while the user is typing
    @ViewBuilder
    private var addChip: some View {
        if isAdding {
            TextField("", text: $searchText, prompt: Text("Add an interest").foregroundStyle(Theme.placeholder))
                .font(.system(size: 18))
                .focused($addFieldFocused)
                .submitLabel(.done)
                .onSubmit(addItem)
                .autocorrectionDisabled()
                .padding(.horizontal, 14)
                .frame(width: 220, height: 39)
                .background(.white, in: Capsule())
                .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
                .onAppear { addFieldFocused = true }
                .onChange(of: addFieldFocused) { _, focused in
                    // Tapping away from an empty field turns it back into the "+ Add" chip
                    if !focused && searchText.isBlank {
                        isAdding = false
                    }
                }
        } else {
            Button {
                searchText = ""
                isAdding = true
            } label: {
                Chip(title: "+ Add", style: .white)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add an interest")
        }
    }

    // Removes an interest when its X is tapped
    private func deleteItem(_ interest: String) {
        profile.interests.removeAll { $0 == interest }
    }

    // Adds the typed interest to the end of the list and prevents duplicates
    private func addItem() {
        if let interest = profile.interests.cleanedNewItem(searchText) {
            profile.interests.append(interest)
            searchText = ""
            isAdding = false
        } else if searchText.isBlank {
            isAdding = false
        } else {
            duplicateText = searchText.trimmingCharacters(in: .whitespaces)
            showDuplicateAlert = true
        }
    }
}

#Preview {
    InterestsForm(profile: UserProfile(firstName: "John"))
        .padding()
        .background(Theme.background)
}
