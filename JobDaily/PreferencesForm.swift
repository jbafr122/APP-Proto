//
//  PreferencesForm.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  The Location / Work Type / Salary range / Job Titles form, moved out of JobSpec so step 4 and
//  the Edit Preferences screen share one copy (they used to be two near-identical files)

import SwiftUI

struct PreferencesForm: View {
    @Binding var preferences: JobPreferences // Step 4 binds the profile's preferences; Edit Preferences binds a draft copy

    @State private var searchText: String = "" // Location being typed
    @State private var titleText: String = "" // Job title being typed
    @State private var addingTitle = false // True while the "+ Add title" field is open
    @State private var showDuplicateLocation = false
    @State private var showDuplicateTitle = false
    @State private var duplicateText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            // Location: type and press return to add; each location is a yellow chip with an X
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Location")
                PillSearchField(placeholder: "Add a location", text: $searchText, onSubmit: addLocations)
                if !preferences.locations.isEmpty {
                    FlowLayout {
                        ForEach(preferences.locations, id: \.self) { name in
                            Chip(title: name) {
                                preferences.locations.removeAll { $0 == name }
                            }
                        }
                    }
                }
            }

            // Work Type: tap to select or unselect. Selected = yellow, unselected = white
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Work Type")
                FlowLayout {
                    ForEach(WorkType.allCases) { option in
                        let isSelected = preferences.workTypes.contains(option)
                        Button {
                            if isSelected {
                                preferences.workTypes.remove(option)
                            } else {
                                preferences.workTypes.insert(option)
                            }
                        } label: {
                            Chip(title: option.rawValue, style: isSelected ? .yellow : .white)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
            }

            // Salary range: numbers only, and the minimum can't be above the maximum
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Salary range")
                HStack(spacing: 12) {
                    salaryBox(placeholder: "Min", value: $preferences.salaryMin)
                    Text("to")
                        .font(.system(size: 16))
                    salaryBox(placeholder: "Max", value: $preferences.salaryMax)
                }
                if !preferences.salaryRangeIsValid {
                    Text("The minimum can't be higher than the maximum.")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.error)
                }
            }

            // Job Titles: "+ Add title" on top, newest titles right under it
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Job Titles")
                if addingTitle {
                    InlineAddField(placeholder: "Job title", text: $titleText, onAdd: addItem, onCancel: { addingTitle = false })
                } else {
                    AddRowButton(title: "Add title") {
                        titleText = ""
                        addingTitle = true
                    }
                }
                ForEach(preferences.jobTitles, id: \.self) { title in
                    RemovableRow(title: title) {
                        preferences.jobTitles.removeAll { $0 == title }
                    }
                }
            }
        }
        .foregroundStyle(.black)
        .animation(.easeInOut(duration: 0.2), value: preferences)
        // Alerts for if duplicates are entered in the location or job title fields
        .alert("Duplicate Text", isPresented: $showDuplicateLocation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("'\(duplicateText)' is already added.")
        }
        .alert("Duplicate Text", isPresented: $showDuplicateTitle) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("'\(duplicateText)' is already added.")
        }
    }

    // One salary box (#F8F8F8 in Figma). Only digits are kept, so the value is always a whole number or empty
    private func salaryBox(placeholder: String, value: Binding<Int?>) -> some View {
        let text = Binding<String>(
            get: { value.wrappedValue.map { String($0) } ?? "" },
            set: { newText in
                let digits = String(newText.filter(\.isNumber).prefix(7)) // Up to $9,999,999
                value.wrappedValue = Int(digits)
            }
        )
        return HStack(spacing: 4) {
            Text("$")
                .foregroundStyle(Theme.placeholder)
            TextField("", text: text, prompt: Text(placeholder).foregroundStyle(Theme.placeholder))
                .keyboardType(.numberPad)
        }
        .font(.system(size: 16))
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(Theme.secondaryFill, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
    }

    // add locations
    private func addLocations() {
        if let location = preferences.locations.cleanedNewItem(searchText) {
            preferences.locations.append(location)
            searchText = ""
        } else if !searchText.isBlank {
            duplicateText = searchText.trimmingCharacters(in: .whitespaces)
            showDuplicateLocation = true
        }
    }

    // Add job titles (newest at the top)
    private func addItem() {
        if let title = preferences.jobTitles.cleanedNewItem(titleText) {
            preferences.jobTitles.insert(title, at: 0)
            titleText = ""
            addingTitle = false
        } else if titleText.isBlank {
            addingTitle = false
        } else {
            duplicateText = titleText.trimmingCharacters(in: .whitespaces)
            showDuplicateTitle = true
        }
    }
}

#Preview {
    @Previewable @State var preferences = JobPreferences(locations: ["Remote"], workTypes: [.summerInternship])
    ScrollView {
        PreferencesForm(preferences: $preferences)
            .padding()
    }
    .background(Theme.background)
}
